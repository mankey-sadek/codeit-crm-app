import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Repository for demo mode data with filtering support
/// Follows Repository pattern for clean separation of concerns
class DemoRepository {
  DemoRepository._();
  static final DemoRepository instance = DemoRepository._();

  Map<String, dynamic>? _fixtures;

  /// Load demo fixtures from assets
  Future<void> load() async {
    if (_fixtures != null) return;
    try {
      final raw = await rootBundle.loadString('assets/demo/api.json');
      _fixtures = Map<String, dynamic>.from(jsonDecode(raw));
      if (kDebugMode) {
        debugPrint('[DemoRepository] Loaded ${_fixtures?.length ?? 0} fixtures');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[DemoRepository] Failed to load fixtures: $e');
      }
      _fixtures = {};
    }
  }

  /// Get data for a specific endpoint with optional filtering
  Map<String, dynamic>? getData(
    String method,
    String path, {
    Map<String, dynamic>? queryParams,
  }) {
    final key = '$method $path';
    dynamic rawData = _fixtures?[key];

    // Try to find by pattern if not found directly
    if (rawData == null && method == 'GET') {
      final base = path.replaceAll(RegExp(r'/\d+(?=/|$)'), '/{id}');
      final entries = _fixtures?.entries;
      if (entries != null) {
        rawData = entries
            .firstWhere(
              (e) =>
                  e.key.replaceAll(RegExp(r'/\d+(?=/|$)'), '/{id}') ==
                  '$method $base',
              orElse: () => const MapEntry('', null),
            )
            .value;
      }
    }

    // Default empty response
    if (rawData == null) {
      rawData = method == 'GET'
          ? {'data': []}
          : {'ok': true, 'message': 'تم (نسخة العرض).'};
    }

    // Deep clone to avoid mutation
    final data = _deepClone(rawData);

    // Apply filtering if query params exist
    if (queryParams != null && queryParams.isNotEmpty && method == 'GET') {
      final filtered = _applyFilters(data, queryParams, path);
      return filtered is Map<String, dynamic> ? filtered : null;
    }

    return data is Map<String, dynamic> ? data : null;
  }

  /// Deep clone data to prevent mutation of original fixtures
  dynamic _deepClone(dynamic data) {
    if (data is Map) {
      try {
        return jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[DemoRepository] Clone failed: $e');
        }
        return <String, dynamic>{};
      }
    }
    return data;
  }

  /// Apply query parameter filters to data
  Map<String, dynamic> _applyFilters(
    dynamic data,
    Map<String, dynamic> queryParams,
    String path,
  ) {
    if (data is! Map || data['data'] is! List) {
      return data as Map<String, dynamic>;
    }

    var items = List<dynamic>.from(data['data']);
    final originalCount = items.length;

    // Apply each filter
    queryParams.forEach((key, value) {
      // Skip pagination and search params
      if (key == 'page' || key == 'q') return;

      items = items.where((item) {
        if (item is! Map) return false;
        if (!item.containsKey(key)) return false;
        return item[key].toString() == value.toString();
      }).toList();
    });

    if (kDebugMode && items.length != originalCount) {
      debugPrint(
        '[DemoRepository] Filtered $path: $originalCount → ${items.length} items',
      );
    }

    // Update data with filtered items
    final result = Map<String, dynamic>.from(data);
    result['data'] = items;

    // Update metadata
    if (result['meta'] is Map) {
      final meta = Map<String, dynamic>.from(result['meta']);
      meta['total'] = items.length;
      final perPage = meta['per_page'] ?? 15;
      meta['last_page'] = perPage > 0 ? (items.length / perPage).ceil() : 1;
      result['meta'] = meta;
    }

    return result;
  }

  /// Clear cached fixtures (useful for testing)
  void clear() {
    _fixtures = null;
  }
}
