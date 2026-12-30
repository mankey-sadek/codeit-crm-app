import 'dart:collection';

import 'package:flutter/foundation.dart';

/// Memoization utility for expensive function calls
/// Caches results based on function arguments
class Memoizer<T, R> {
  Memoizer({this.maxSize = 100, this.ttl});

  final int maxSize;
  final Duration? ttl;

  final LinkedHashMap<String, _MemoEntry<R>> _cache = LinkedHashMap();

  /// Get or compute value
  R call(T args, R Function(T) compute) {
    final key = _keyFor(args);

    // Check cache
    final entry = _cache[key];
    if (entry != null && !entry.isExpired(ttl)) {
      // Move to end (LRU)
      _cache.remove(key);
      _cache[key] = entry;

      if (kDebugMode) {
        debugPrint('[Memoizer] Cache hit: $key');
      }

      return entry.value;
    }

    // Compute new value
    final value = compute(args);

    // Cache it
    _cache[key] = _MemoEntry(value);

    // Evict oldest if over limit
    if (_cache.length > maxSize) {
      _cache.remove(_cache.keys.first);
    }

    if (kDebugMode) {
      debugPrint('[Memoizer] Cache miss: $key (computed)');
    }

    return value;
  }

  /// Get or compute value asynchronously
  Future<R> callAsync(T args, Future<R> Function(T) compute) async {
    final key = _keyFor(args);

    // Check cache
    final entry = _cache[key];
    if (entry != null && !entry.isExpired(ttl)) {
      // Move to end (LRU)
      _cache.remove(key);
      _cache[key] = entry;

      if (kDebugMode) {
        debugPrint('[Memoizer] Cache hit: $key');
      }

      return entry.value;
    }

    // Compute new value
    final value = await compute(args);

    // Cache it
    _cache[key] = _MemoEntry(value);

    // Evict oldest if over limit
    if (_cache.length > maxSize) {
      _cache.remove(_cache.keys.first);
    }

    if (kDebugMode) {
      debugPrint('[Memoizer] Cache miss: $key (computed async)');
    }

    return value;
  }

  /// Clear cache
  void clear() {
    _cache.clear();
  }

  /// Generate cache key from arguments
  String _keyFor(T args) {
    if (args is Map) {
      // Sort map keys for consistent hashing
      final sorted = Map.fromEntries(
        (args as Map).entries.toList()
          ..sort((a, b) => a.key.toString().compareTo(b.key.toString())),
      );
      return sorted.toString();
    }
    return args.toString();
  }

  /// Get cache statistics
  Map<String, dynamic> get stats => {
    'size': _cache.length,
    'maxSize': maxSize,
    'ttl': ttl?.inSeconds,
    'hitRate': 'n/a', // Would need separate hit/miss counters
  };
}

/// Cache entry with timestamp
class _MemoEntry<T> {
  _MemoEntry(this.value) : timestamp = DateTime.now();

  final T value;
  final DateTime timestamp;

  bool isExpired(Duration? ttl) {
    if (ttl == null) return false;
    return DateTime.now().difference(timestamp) > ttl;
  }
}

/// Simple memoization decorator
class Memo {
  /// Memoize a function with single argument
  static R Function(T) memoize1<T, R>(
    R Function(T) fn, {
    int maxSize = 100,
    Duration? ttl,
  }) {
    final memoizer = Memoizer<T, R>(maxSize: maxSize, ttl: ttl);
    return (T arg) => memoizer(arg, fn);
  }

  /// Memoize a function with two arguments
  static R Function(T1, T2) memoize2<T1, T2, R>(
    R Function(T1, T2) fn, {
    int maxSize = 100,
    Duration? ttl,
  }) {
    final memoizer = Memoizer<_Tuple2<T1, T2>, R>(maxSize: maxSize, ttl: ttl);
    return (T1 arg1, T2 arg2) =>
        memoizer(_Tuple2(arg1, arg2), (args) => fn(args.item1, args.item2));
  }

  /// Memoize a function with three arguments
  static R Function(T1, T2, T3) memoize3<T1, T2, T3, R>(
    R Function(T1, T2, T3) fn, {
    int maxSize = 100,
    Duration? ttl,
  }) {
    final memoizer = Memoizer<_Tuple3<T1, T2, T3>, R>(
      maxSize: maxSize,
      ttl: ttl,
    );
    return (T1 arg1, T2 arg2, T3 arg3) => memoizer(
      _Tuple3(arg1, arg2, arg3),
      (args) => fn(args.item1, args.item2, args.item3),
    );
  }

  /// Memoize an async function
  static Future<R> Function(T) memoizeAsync<T, R>(
    Future<R> Function(T) fn, {
    int maxSize = 100,
    Duration? ttl,
  }) {
    final memoizer = Memoizer<T, R>(maxSize: maxSize, ttl: ttl);
    return (T arg) => memoizer.callAsync(arg, fn);
  }
}

/// Tuple classes for multi-argument memoization
class _Tuple2<T1, T2> {
  const _Tuple2(this.item1, this.item2);
  final T1 item1;
  final T2 item2;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _Tuple2<T1, T2> &&
          runtimeType == other.runtimeType &&
          item1 == other.item1 &&
          item2 == other.item2;

  @override
  int get hashCode => Object.hash(item1, item2);

  @override
  String toString() => '($item1, $item2)';
}

class _Tuple3<T1, T2, T3> {
  const _Tuple3(this.item1, this.item2, this.item3);
  final T1 item1;
  final T2 item2;
  final T3 item3;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _Tuple3<T1, T2, T3> &&
          runtimeType == other.runtimeType &&
          item1 == other.item1 &&
          item2 == other.item2 &&
          item3 == other.item3;

  @override
  int get hashCode => Object.hash(item1, item2, item3);

  @override
  String toString() => '($item1, $item2, $item3)';
}

/// Example usage:
///
/// ```dart
/// // Simple memoization
/// final expensive = Memo.memoize1((int n) {
///   // Heavy computation
///   return n * n;
/// });
///
/// // With TTL
/// final cached = Memo.memoize1(
///   (String key) => fetchFromApi(key),
///   ttl: Duration(minutes: 5),
/// );
///
/// // Multiple arguments
/// final compute = Memo.memoize2((int a, int b) => a + b);
/// ```
