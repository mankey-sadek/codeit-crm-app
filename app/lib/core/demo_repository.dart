import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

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
      rawData = _findByPattern(method, path);
    }

    // Default empty response
    if (rawData == null) {
      rawData = _defaultResponse(method);
    }

    // Deep clone to avoid mutation
    final data = _deepClone(rawData);

    // Apply filtering if query params exist
    if (queryParams != null && queryParams.isNotEmpty && method == 'GET') {
      final filtered = _applyFilters(data, queryParams, path);
      return filtered;
    }

    return data is Map<String, dynamic> ? data : null;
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
        ? {'data': [], 'meta': {'total': 0}}
        : {'ok': true, 'message': 'تم (نسخة العرض).'};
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
    // Early return if data is not in expected format
    if (data is! Map<String, dynamic> || data['data'] is! List) {
      return data is Map<String, dynamic> ? data : {};
    }

    var items = List<dynamic>.from(data['data'] as List);
    final originalCount = items.length;

    // Apply each filter efficiently
    for (final entry in queryParams.entries) {
      final key = entry.key;
      final value = entry.value;
      
      // Skip pagination and search params
      if (key == 'page' || key == 'q') continue;

      items = items.where((item) {
        return item is Map<String, dynamic> &&
            item.containsKey(key) &&
            item[key].toString() == value.toString();
      }).toList();
    }

    if (kDebugMode && items.length != originalCount) {
      debugPrint(
        '[DemoRepository] Filtered $path: $originalCount → ${items.length} items',
      );
    }

    // Create result with updated items and metadata
    return {
      ...data,
      'data': items,
      if (data.containsKey('meta'))
        'meta': _updateMeta(data['meta'] as Map<String, dynamic>?, items.length),
    };
  }

  /// Update metadata for filtered results
  Map<String, dynamic> _updateMeta(Map<String, dynamic>? originalMeta, int itemCount) {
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
  }
}
