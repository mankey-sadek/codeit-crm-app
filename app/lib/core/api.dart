import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'obj.dart';
import 'api_cache.dart';

const kApiBase = String.fromEnvironment(
  'API',
  defaultValue: 'https://crm.coditvision.com/api/mobile/v1',
);
const kDemo = bool.fromEnvironment('DEMO');

/// The store reviewers' sign-in: opens the demo (made-up data bundled in the app, nothing reaches the CRM).
const kReviewEmail = 'review@coditvision.com';
const kReviewPassword = 'CodeIt-Review-2026';
const kAppBuild = int.fromEnvironment('BUILD', defaultValue: 1);

class ApiError implements Exception {
  ApiError(
    this.message, {
    this.code = '',
    this.status = 0,
    this.details = const {},
  });
  final String message, code;
  final int status;
  final Map<String, dynamic> details;
  bool get unauthorized => status == 401;
  @override
  String toString() => message;
}

/// Talks to /api/mobile/v1 with the login token. In DEMO builds it answers from bundled
/// sample responses recorded from a real CRM, so the app can be shown without a server.
class Api {
  Api._();
  static final Api I = Api._();

  /// Demo answers instead of the CRM: DEMO builds, or after the reviewers' sign-in.
  static bool demo = kDemo;

  // on the Mac: the login keychain, which needs no paid Apple team to sign the app
  final _store = const FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );
  String? _token;
  void Function()? onUnauthorized;

  late final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: kApiBase.endsWith('/') ? kApiBase : '$kApiBase/',
            connectTimeout: const Duration(seconds: 10), // Reasonable: 10s for connection
            receiveTimeout: const Duration(seconds: 20), // Reasonable: 20s for response
            // No sendTimeout - let file uploads take as long as needed
            headers: {
              'Accept': 'application/json',
              'X-Locale': 'ar',
              'X-App-Build': '$kAppBuild',
            },
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (o, h) {
              if (_token != null) o.headers['Authorization'] = 'Bearer $_token';
              if (demo) return h.resolve(_demo(o));
              h.next(o);
            },
          ),
        );

  Map<String, String> get authHeaders => {
    if (_token != null) 'Authorization': 'Bearer $_token',
  };
  bool get hasToken => _token != null;

  Future<void> load() async {
    if (demo) {
      _token = 'demo';
      return;
    }
    try {
      _token = await _store.read(key: 'token');
    } catch (_) {
      _token = null;
    }
  }

  Future<void> saveToken(String? t) async {
    _token = t;
    if (demo) return;
    // The keychain can refuse (e.g. an app signed without the usual entitlements). Signing in must
    // still work: the token then lives in memory only, and the next start asks to sign in again.
    try {
      if (t == null) {
        await _store.delete(key: 'token');
      } else {
        await _store.write(key: 'token', value: t);
      }
    } catch (e) {
      debugPrint('token storage: $e');
    }
  }

  Future<Obj> get(String path, [Map<String, dynamic>? q]) =>
      _wrap(() => dio.get(path, queryParameters: _clean(q)));
  Future<Obj> post(String path, [Object? body]) =>
      _wrap(() => dio.post(path, data: body));
  Future<Obj> put(String path, [Object? body]) =>
      _wrap(() => dio.put(path, data: body));
  Future<Obj> delete(String path) => _wrap(() => dio.delete(path));

  /// GET with caching support
  Future<Obj> getCached(
    String path, {
    Map<String, dynamic>? query,
    String? cacheKey,
    Duration? ttl,
    bool forceRefresh = false,
  }) async {
    final key = cacheKey ?? _buildCacheKey(path, query);

    if (!forceRefresh) {
      final cached = await ApiCache.I.get(key);
      if (cached != null) {
        return Obj.of(cached);
      }
    }

    final result = await get(path, query);
    await ApiCache.I.set(key, result.j, ttl: ttl);
    return result;
  }

  /// Invalidate cache for a specific key
  Future<void> invalidateCache(String key) async {
    await ApiCache.I.remove(key);
  }

  /// Clear all cache
  Future<void> clearCache() async {
    await ApiCache.I.clear();
  }

  String _buildCacheKey(String path, Map<String, dynamic>? query) {
    if (query == null || query.isEmpty) return path;
    final sorted = Map.fromEntries(
      query.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
    return '$path?${Uri(queryParameters: sorted.map((k, v) => MapEntry(k, v.toString()))).query}';
  }

  Map<String, dynamic>? _clean(Map<String, dynamic>? q) => q == null
      ? null
      : (Map.of(q)..removeWhere((k, v) => v == null || v == ''));

  Future<Obj> _wrap(Future<Response> Function() f) async {
    try {
      final r = await f();
      final data = r.data is String && (r.data as String).isNotEmpty
          ? jsonDecode(r.data)
          : r.data;
      return Obj.of(data);
    } on DioException catch (e) {
      final status = e.response?.statusCode ?? 0;
      final body = e.response?.data;
      String msg = 'حصلت مشكلة. جرّب تاني.';
      String code = '';
      Map<String, dynamic> details = {};
      if (body is Map && body['error'] is Map) {
        msg = '${body['error']['message'] ?? msg}';
        code = '${body['error']['code'] ?? ''}';
        if (body['error']['details'] is Map) {
          details = Map<String, dynamic>.from(body['error']['details']);
        }
      } else if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        msg = 'مفيش اتصال بالسيرفر. اتأكد من النت.';
        code = 'offline';
      } else if (status == 429) {
        msg = 'طلبات كتير ورا بعض. استنى دقيقة.';
      } else {
        // say what happened, so a screenshot is enough to find the cause
        msg = 'حصلت مشكلة (${status > 0 ? status : e.type.name}). جرّب تاني.';
        debugPrint(
          'api ${e.requestOptions.method} ${e.requestOptions.path}: $status ${e.type} ${e.error}',
        );
      }
      if (status == 401 && !demo) {
        await saveToken(null);
        onUnauthorized?.call();
      }
      throw ApiError(msg, code: code, status: status, details: details);
    }
  }

  /* ---------- demo answers ---------- */
  static Map<String, dynamic>? _fixtures;

  static Future<void> loadDemo() async {
    if (!demo || _fixtures != null) return;
    final raw = await rootBundle.loadString('assets/demo/api.json');
    _fixtures = Map<String, dynamic>.from(jsonDecode(raw));
  }

  Response _demo(RequestOptions o) {
    final path = o.path.startsWith('/') ? o.path.substring(1) : o.path;
    final key = '${o.method} $path';
    dynamic rawData = _fixtures?[key];
    if (rawData == null && o.method == 'GET') {
      // list endpoints: ignore query; detail: fall back to the first recorded id of that kind
      final base = path.replaceAll(RegExp(r'/\d+(?=/|$)'), '/{id}');
      rawData = _fixtures?.entries
          .firstWhere(
            (e) =>
                e.key.replaceAll(RegExp(r'/\d+(?=/|$)'), '/{id}') ==
                'GET $base',
            orElse: () => const MapEntry('', null),
          )
          .value;
    }
    rawData ??= o.method == 'GET'
        ? {'data': []}
        : {'ok': true, 'message': 'تم (نسخة العرض).'};
    
    // Deep clone to avoid mutating the original fixtures
    dynamic data = rawData is Map 
        ? jsonDecode(jsonEncode(rawData))  // Deep clone via JSON
        : rawData;
    
    // Apply query parameter filtering for demo mode
    if (o.method == 'GET' && o.queryParameters.isNotEmpty && data is Map) {
      final queryParams = o.queryParameters;
      
      if (kDebugMode) {
        debugPrint('[demo filter] Path: $path');
        debugPrint('[demo filter] Query params: $queryParams');
        debugPrint('[demo filter] Original data length: ${data['data'] is List ? (data['data'] as List).length : 0}');
      }
      
      // Filter the data array if it exists
      if (data['data'] is List) {
        var items = List<dynamic>.from(data['data']);
        
        // Apply status filter for careers endpoint
        if (path.contains('careers') && queryParams.containsKey('status')) {
          final statusFilter = queryParams['status'];
          
          if (kDebugMode) {
            debugPrint('[demo filter] Filtering careers by status=$statusFilter');
            debugPrint('[demo filter] Before filter: ${items.length} items');
          }
          
          items = items.where((item) {
            if (item is Map && item.containsKey('status')) {
              final itemStatus = item['status'];
              final match = itemStatus == statusFilter;
              if (kDebugMode) {
                debugPrint('[demo filter]   Item ${item['name']}: status=$itemStatus, match=$match');
              }
              return match;
            }
            return false;
          }).toList();
          
          if (kDebugMode) {
            debugPrint('[demo filter] After filter: ${items.length} items');
          }
        }
        
        // Apply generic key-value filters for other parameters
        queryParams.forEach((key, value) {
          if (key != 'page' && key != 'q' && key != 'status') {
            items = items.where((item) {
              if (item is Map && item.containsKey(key)) {
                return item[key].toString() == value.toString();
              }
              return false;
            }).toList();
          }
        });
        
        // Update data with filtered items
        data['data'] = items;
        
        // Update meta if it exists
        if (data['meta'] is Map) {
          final meta = Map<String, dynamic>.from(data['meta']);
          meta['total'] = items.length;
          meta['last_page'] = (items.length / (meta['per_page'] ?? 15)).ceil();
          data['meta'] = meta;
        }
        
        if (kDebugMode) {
          debugPrint('[demo filter] Final data length: ${data['data'].length}');
        }
      }
    }
    
    if (kDebugMode) {
      final itemCount = data is Map && data['data'] is List ? (data['data'] as List).length : 0;
      debugPrint('[demo] $key → $itemCount items');
    }
    return Response(requestOptions: o, statusCode: 200, data: data);
  }
}
