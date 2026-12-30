import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// Repository for demo mode data with filtering support
/// Follows Repository pattern for clean separation of concerns
/// Optimized with smart caching to avoid expensive repeated computations
class DemoRepository {
  DemoRepository._();
  static final DemoRepository instance = DemoRepository._();

  Map<String, dynamic>? _fixtures;

  // Performance: LRU cache for filtered results
  final Map<String, _CachedResult> _cache = {};
  static const int _maxCacheSize = 100;
  static const Duration _cacheTTL = Duration(seconds: 30);

  /// Load demo fixtures from assets
  /// ⚡ Optimized: uses lazy loading - doesn't block if already loaded
  Future<void> load() async {
    if (_fixtures != null) return; // Already loaded

    // Start loading in background
    return _loadAsync();
  }

  Future<void> _loadAsync() async {
    try {
      final stopwatch = Stopwatch()..start();
      final raw = await rootBundle.loadString('assets/demo/api.json');
      _fixtures = Map<String, dynamic>.from(jsonDecode(raw));
      stopwatch.stop();
      if (kDebugMode) {
        debugPrint(
          '[DemoRepository] ✅ Loaded ${_fixtures?.length ?? 0} fixtures in ${stopwatch.elapsedMilliseconds}ms',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[DemoRepository] ❌ Failed to load fixtures: $e');
      }
      _fixtures = {};
    }
  }

  /// Get data for a specific endpoint with optional filtering
  /// Uses smart caching to avoid expensive operations
  Map<String, dynamic> getData(
    String method,
    String path, {
    Map<String, dynamic>? queryParams,
  }) {
    // Build cache key
    final cacheKey = _buildCacheKey(method, path, queryParams);

    // Check cache first
    final cached = _cache[cacheKey];
    if (cached != null && !cached.isExpired) {
      if (kDebugMode) {
        debugPrint('[DemoRepository] Cache hit: $cacheKey');
      }
      return cached.data;
    }

    final key = '$method $path';
    dynamic rawData = _fixtures?[key];

    // Try to find by pattern if not found directly
    rawData ??= (method == 'GET' ? _findByPattern(method, path) : null);

    // Default empty response if still null
    rawData ??= _defaultResponse(method);

    // Clone and filter
    Map<String, dynamic> result;
    if (queryParams != null && queryParams.isNotEmpty && method == 'GET') {
      // Clone once
      final data = _shallowClone(rawData);
      result = _applyFilters(data, queryParams, path);
    } else {
      result = _shallowClone(rawData);
    }

    // Cache the result
    _cache[cacheKey] = _CachedResult(result);

    // Limit cache size (remove oldest)
    _evictOldestIfNeeded();

    return result;
  }

  /// Get data asynchronously with isolate support for large datasets
  /// Use this for datasets >100 items to avoid blocking main thread
  Future<Map<String, dynamic>> getDataAsync(
    String method,
    String path, {
    Map<String, dynamic>? queryParams,
  }) async {
    // Build cache key
    final cacheKey = _buildCacheKey(method, path, queryParams);

    // Check cache first
    final cached = _cache[cacheKey];
    if (cached != null && !cached.isExpired) {
      if (kDebugMode) {
        debugPrint('[DemoRepository] Cache hit: $cacheKey');
      }
      return cached.data;
    }

    final key = '$method $path';
    dynamic rawData = _fixtures?[key];

    // Try to find by pattern if not found directly
    rawData ??= (method == 'GET' ? _findByPattern(method, path) : null);

    // Default empty response if still null
    rawData ??= _defaultResponse(method);

    // Clone and filter
    Map<String, dynamic> result;
    if (queryParams != null && queryParams.isNotEmpty && method == 'GET') {
      final dataList = rawData is Map && rawData['data'] is List
          ? rawData['data'] as List
          : [];

      // For large datasets (>100 items), use isolate
      if (dataList.length > 100) {
        if (kDebugMode) {
          debugPrint(
            '[DemoRepository] Using isolate for ${dataList.length} items',
          );
        }
        final clonedData = _shallowClone(rawData);
        result = await compute(
          _filterInIsolate,
          _FilterParams(clonedData, queryParams, path),
        );
      } else {
        // Small datasets - run synchronously
        final data = _shallowClone(rawData);
        result = _applyFilters(data, queryParams, path);
      }
    } else {
      result = _shallowClone(rawData);
    }

    // Cache the result
    _cache[cacheKey] = _CachedResult(result);

    // Limit cache size (remove oldest)
    _evictOldestIfNeeded();

    return result;
  }

  /// Build cache key from method, path, and query params
  String _buildCacheKey(
    String method,
    String path,
    Map<String, dynamic>? queryParams,
  ) {
    if (queryParams == null || queryParams.isEmpty) {
      return '$method:$path';
    }
    final sortedKeys = queryParams.keys.toList()..sort();
    final queryStr = sortedKeys.map((k) => '$k=${queryParams[k]}').join('&');
    return '$method:$path?$queryStr';
  }

  /// Evict oldest cache entries when limit is reached
  void _evictOldestIfNeeded() {
    if (_cache.length <= _maxCacheSize) return;

    // Find and remove oldest entry
    String? oldestKey;
    DateTime? oldestTime;

    for (final entry in _cache.entries) {
      if (oldestTime == null || entry.value.timestamp.isBefore(oldestTime)) {
        oldestTime = entry.value.timestamp;
        oldestKey = entry.key;
      }
    }

    if (oldestKey != null) {
      _cache.remove(oldestKey);
    }
  }

  /// Clear cache (useful when data changes)
  void clearCache() {
    _cache.clear();
  }

  /// Find data by pattern matching (for endpoints with IDs)
  dynamic _findByPattern(String method, String path) {
    final entries = _fixtures?.entries;
    if (entries == null) return null;

    final base = path.replaceAll(RegExp(r'/\d+(?=/|$)'), '/{id}');
    return entries
        .firstWhere(
          (e) =>
              e.key.replaceAll(RegExp(r'/\d+(?=/|$)'), '/{id}') ==
              '$method $base',
          orElse: () => const MapEntry('', null),
        )
        .value;
  }

  /// Get default response for empty results
  Map<String, dynamic> _defaultResponse(String method) {
    return method == 'GET'
        ? {
            'data': [],
            'meta': {'total': 0},
          }
        : {'ok': true, 'message': 'تم (نسخة العرض).'};
  }

  /// Performance: Shallow clone with List.from (faster than jsonDecode/jsonEncode)
  /// Only deep clones when necessary
  Map<String, dynamic> _shallowClone(dynamic data) {
    if (data is! Map<String, dynamic>) return {};

    return {
      ...data,
      if (data['data'] is List) 'data': List.from(data['data'] as List),
      if (data['meta'] is Map)
        'meta': Map<String, dynamic>.from(data['meta'] as Map),
    };
  }

  /// Apply query parameter filters to data
  Map<String, dynamic> _applyFilters(
    Map<String, dynamic> data,
    Map<String, dynamic> queryParams,
    String path,
  ) {
    // Early return if data is not in expected format
    if (data['data'] is! List) return data;

    var items = data['data'] as List;
    final originalCount = items.length;

    // Performance: Filter in-place when possible
    final filters = <String, dynamic>{};
    for (final entry in queryParams.entries) {
      final key = entry.key;
      final value = entry.value;

      // Skip pagination and search params
      if (key == 'page' || key == 'q') continue;

      filters[key] = value;
    }

    // Only filter if we have filters
    if (filters.isNotEmpty) {
      items = items.where((item) {
        if (item is! Map<String, dynamic>) return false;

        // Check all filters
        for (final entry in filters.entries) {
          final itemValue = item[entry.key];
          final filterValue = entry.value;

          if (!item.containsKey(entry.key)) return false;

          // Smart comparison: handle boolean/string conversions
          if (!_valuesMatch(itemValue, filterValue)) {
            return false;
          }
        }
        return true;
      }).toList();

      if (kDebugMode && items.length != originalCount) {
        debugPrint(
          '[DemoRepository] Filtered $path: $originalCount → ${items.length}',
        );
      }
    }

    // Create result with updated items and metadata
    return {
      ...data,
      'data': items,
      if (data.containsKey('meta'))
        'meta': _updateMeta(
          data['meta'] as Map<String, dynamic>?,
          items.length,
        ),
    };
  }

  /// Smart value matching that handles type conversions
  bool _valuesMatch(dynamic itemValue, dynamic filterValue) {
    // Exact match
    if (itemValue == filterValue) return true;

    // String comparison
    final itemStr = itemValue.toString();
    final filterStr = filterValue.toString();
    if (itemStr == filterStr) return true;

    // Boolean conversions: true/false, 1/0, yes/no
    if (itemValue is bool || filterValue is bool) {
      final itemBool = _toBool(itemValue);
      final filterBool = _toBool(filterValue);
      if (itemBool != null && filterBool != null) {
        return itemBool == filterBool;
      }
    }

    return false;
  }

  /// Convert various formats to boolean
  bool? _toBool(dynamic value) {
    if (value is bool) return value;
    if (value == null) return null;

    final str = value.toString().toLowerCase();
    if (str == 'true' || str == '1' || str == 'yes') return true;
    if (str == 'false' || str == '0' || str == 'no') return false;

    return null;
  }

  /// Update metadata for filtered results
  Map<String, dynamic> _updateMeta(
    Map<String, dynamic>? originalMeta,
    int itemCount,
  ) {
    if (originalMeta == null) return {};

    final meta = Map<String, dynamic>.from(originalMeta);
    meta['total'] = itemCount;

    final perPage = meta['per_page'] as int? ?? 15;
    meta['last_page'] = perPage > 0 ? (itemCount / perPage).ceil() : 1;

    return meta;
  }

  /// Clear cached fixtures (useful for testing)
  void clear() {
    _fixtures = null;
    _cache.clear();
  }
}

/// Cache entry with expiration
class _CachedResult {
  final Map<String, dynamic> data;
  final DateTime timestamp;

  _CachedResult(this.data) : timestamp = DateTime.now();

  bool get isExpired {
    return DateTime.now().difference(timestamp) > DemoRepository._cacheTTL;
  }
}

/// Parameters for isolate filtering
class _FilterParams {
  final Map<String, dynamic> data;
  final Map<String, dynamic> queryParams;
  final String path;

  _FilterParams(this.data, this.queryParams, this.path);
}

/// Top-level function for isolate filtering (required by compute())
Map<String, dynamic> _filterInIsolate(_FilterParams params) {
  return _applyFiltersStatic(params.data, params.queryParams, params.path);
}

/// Static version of _applyFilters for use in isolate
Map<String, dynamic> _applyFiltersStatic(
  Map<String, dynamic> data,
  Map<String, dynamic> queryParams,
  String path,
) {
  // Early return if data is not in expected format
  if (data['data'] is! List) return data;

  var items = data['data'] as List;
  final originalCount = items.length;

  // Build filters map
  final filters = <String, dynamic>{};
  for (final entry in queryParams.entries) {
    final key = entry.key;
    final value = entry.value;

    // Skip pagination and search params
    if (key == 'page' || key == 'q') continue;

    filters[key] = value;
  }

  // Only filter if we have filters
  if (filters.isNotEmpty) {
    items = items.where((item) {
      if (item is! Map<String, dynamic>) return false;

      // Check all filters
      for (final entry in filters.entries) {
        if (!item.containsKey(entry.key) ||
            item[entry.key].toString() != entry.value.toString()) {
          return false;
        }
      }
      return true;
    }).toList();

    if (kDebugMode && items.length != originalCount) {
      debugPrint('[Isolate] Filtered $path: $originalCount → ${items.length}');
    }
  }

  // Create result with updated items and metadata
  return {
    ...data,
    'data': items,
    if (data.containsKey('meta'))
      'meta': _updateMetaStatic(
        data['meta'] as Map<String, dynamic>?,
        items.length,
      ),
  };
}

/// Static version of _updateMeta for use in isolate
Map<String, dynamic> _updateMetaStatic(
  Map<String, dynamic>? originalMeta,
  int itemCount,
) {
  if (originalMeta == null) return {};

  final meta = Map<String, dynamic>.from(originalMeta);
  meta['total'] = itemCount;

  final perPage = meta['per_page'] as int? ?? 15;
  meta['last_page'] = perPage > 0 ? (itemCount / perPage).ceil() : 1;

  return meta;
}
