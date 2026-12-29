import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'session.dart';

/// API Response Cache Manager
/// Provides intelligent caching for API responses with TTL support

class ApiCache {
  static final ApiCache _instance = ApiCache._internal();
  factory ApiCache() => _instance;
  ApiCache._internal();

  static ApiCache get I => _instance;

  final Map<String, _CacheEntry> _memoryCache = {};
  SharedPreferences? _prefs;

  // Cache configuration
  static const Duration defaultTTL = Duration(minutes: 5);
  static const Duration shortTTL = Duration(minutes: 1);
  static const Duration mediumTTL = Duration(minutes: 10);
  static const Duration longTTL = Duration(hours: 1);
  static const int maxMemoryCacheSize = 100;

  Future<void> init() async {
    final stopwatch = Stopwatch()..start();
    try {
      _prefs = await SharedPreferences.getInstance();

      // Schedule cleanup asynchronously to avoid blocking init
      Future.microtask(() => _cleanExpiredEntries());

      stopwatch.stop();
      if (stopwatch.elapsedMilliseconds > 50) {
        debugPrint('[ApiCache] Init took ${stopwatch.elapsedMilliseconds}ms');
      }
    } catch (e) {
      stopwatch.stop();
      debugPrint(
        '[ApiCache] Init failed after ${stopwatch.elapsedMilliseconds}ms: $e',
      );
      rethrow;
    }
  }

  /// Get cached data
  Future<Map<String, dynamic>?> get(String key) async {
    // Check memory cache first (fastest)
    final memEntry = _memoryCache[key];
    if (memEntry != null && !memEntry.isExpired) {
      return memEntry.data;
    }

    // Check persistent cache
    if (_prefs != null) {
      final cached = _prefs!.getString(_cacheKey(key));
      if (cached != null) {
        try {
          final entry = _CacheEntry.fromJson(jsonDecode(cached));
          if (!entry.isExpired) {
            // Restore to memory cache
            _memoryCache[key] = entry;
            return entry.data;
          } else {
            // Remove expired entry
            await _prefs!.remove(_cacheKey(key));
          }
        } catch (e) {
          // Invalid cache entry, remove it
          await _prefs!.remove(_cacheKey(key));
        }
      }
    }

    return null;
  }

  /// Set cached data
  Future<void> set(
    String key,
    Map<String, dynamic> data, {
    Duration? ttl,
    bool persistToDisk = false,
  }) async {
    final entry = _CacheEntry(
      data: data,
      timestamp: DateTime.now(),
      ttl: ttl ?? defaultTTL,
    );

    // Store in memory cache
    _memoryCache[key] = entry;
    _ensureMemoryCacheSize();

    // Optionally persist to disk
    if (persistToDisk && _prefs != null) {
      await _prefs!.setString(_cacheKey(key), jsonEncode(entry.toJson()));
    }
  }

  /// Remove specific cache entry
  Future<void> remove(String key) async {
    _memoryCache.remove(key);
    if (_prefs != null) {
      await _prefs!.remove(_cacheKey(key));
    }
  }

  /// Clear all cache
  Future<void> clear() async {
    _memoryCache.clear();
    if (_prefs != null) {
      final keys = _prefs!.getKeys();
      for (final key in keys) {
        if (key.startsWith('cache_')) {
          await _prefs!.remove(key);
        }
      }
    }
  }

  /// Clear expired entries
  void _cleanExpiredEntries() {
    _memoryCache.removeWhere((key, entry) => entry.isExpired);
  }

  /// Ensure memory cache doesn't exceed max size
  void _ensureMemoryCacheSize() {
    if (_memoryCache.length > maxMemoryCacheSize) {
      // Remove oldest entries
      final entries = _memoryCache.entries.toList()
        ..sort((a, b) => a.value.timestamp.compareTo(b.value.timestamp));

      final toRemove = entries.length - maxMemoryCacheSize;
      for (var i = 0; i < toRemove; i++) {
        _memoryCache.remove(entries[i].key);
      }
    }
  }

  /// Get cache key with prefix
  String _cacheKey(String key) => 'cache_$key';

  /// Check if cache exists and is valid
  Future<bool> has(String key) async {
    final data = await get(key);
    return data != null;
  }

  /// Get cache age
  Future<Duration?> getAge(String key) async {
    final memEntry = _memoryCache[key];
    if (memEntry != null) {
      return DateTime.now().difference(memEntry.timestamp);
    }

    if (_prefs != null) {
      final cached = _prefs!.getString(_cacheKey(key));
      if (cached != null) {
        try {
          final entry = _CacheEntry.fromJson(jsonDecode(cached));
          return DateTime.now().difference(entry.timestamp);
        } catch (e) {
          return null;
        }
      }
    }

    return null;
  }
}

/// Cache Entry
class _CacheEntry {
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final Duration ttl;

  _CacheEntry({required this.data, required this.timestamp, required this.ttl});

  bool get isExpired => DateTime.now().difference(timestamp) > ttl;

  Map<String, dynamic> toJson() => {
    'data': data,
    'timestamp': timestamp.toIso8601String(),
    'ttl': ttl.inMilliseconds,
  };

  factory _CacheEntry.fromJson(Map<String, dynamic> json) => _CacheEntry(
    data: Map<String, dynamic>.from(json['data']),
    timestamp: DateTime.parse(json['timestamp']),
    ttl: Duration(milliseconds: json['ttl']),
  );
}

/// Cache Key Builder with user isolation
class CacheKeys {
  /// Get current user ID for cache isolation
  static String _userId() {
    final userId = Session.I.me?.i('id');
    return userId != null ? 'u${userId}_' : '';
  }

  static String home() => '${_userId()}home';
  static String tasks(String who) => '${_userId()}tasks_$who';
  static String task(int id) => '${_userId()}task_$id';
  static String tickets(String? status) =>
      '${_userId()}tickets_${status ?? 'all'}';
  static String ticket(int id) => '${_userId()}ticket_$id';
  static String leads() => '${_userId()}leads';
  static String lead(int id) => '${_userId()}lead_$id';
  static String chat() => '${_userId()}chat';
  static String conversation(int id) => '${_userId()}conversation_$id';
  static String hrMe(String month) => '${_userId()}hr_me_$month';
  static String hrEmployee(int id, String month) =>
      '${_userId()}hr_employee_${id}_$month';
  static String mail(String folder) => '${_userId()}mail_$folder';
  static String projects() => '${_userId()}projects';
  static String project(int id) => '${_userId()}project_$id';
}

/// Cache Strategy Mixin
mixin CacheMixin {
  Future<T> withCache<T>({
    required String key,
    required Future<T> Function() fetch,
    required T Function(Map<String, dynamic>) fromJson,
    required Map<String, dynamic> Function(T) toJson,
    Duration? ttl,
    bool persistToDisk = false,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = await ApiCache.I.get(key);
      if (cached != null) {
        return fromJson(cached);
      }
    }

    final data = await fetch();
    await ApiCache.I.set(
      key,
      toJson(data),
      ttl: ttl,
      persistToDisk: persistToDisk,
    );
    return data;
  }

  Future<void> invalidateCache(String key) async {
    await ApiCache.I.remove(key);
  }

  Future<void> invalidateCachePattern(String pattern) async {
    // This would need more sophisticated implementation
    // For now, just clear all cache
    await ApiCache.I.clear();
  }
}
