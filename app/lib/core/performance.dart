import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Performance Monitoring and Optimization Utilities

/// Debouncer - Prevents rapid repeated calls
class Debouncer {
  Debouncer({required this.duration});

  final Duration duration;
  Timer? _timer;

  void call(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  void cancel() {
    _timer?.cancel();
  }
}

/// Throttler - Limits call frequency
class Throttler {
  Throttler({required this.duration});

  final Duration duration;
  Timer? _timer;
  bool _isThrottled = false;

  void call(VoidCallback action) {
    if (_isThrottled) return;

    action();
    _isThrottled = true;
    _timer = Timer(duration, () {
      _isThrottled = false;
    });
  }

  void cancel() {
    _timer?.cancel();
    _isThrottled = false;
  }
}

/// Lazy Initializer - Defers expensive computations
class Lazy<T> {
  Lazy(this._initializer);

  final T Function() _initializer;
  T? _value;
  bool _isInitialized = false;

  T get value {
    if (!_isInitialized) {
      _value = _initializer();
      _isInitialized = true;
    }
    return _value!;
  }

  bool get isInitialized => _isInitialized;

  void reset() {
    _value = null;
    _isInitialized = false;
  }
}

/// Memoizer - Caches function results
class Memoizer<T> {
  final Map<String, _MemoEntry<T>> _cache = {};
  final Duration? ttl;

  Memoizer({this.ttl});

  T call(String key, T Function() computation) {
    final entry = _cache[key];
    if (entry != null && !entry.isExpired(ttl)) {
      return entry.value;
    }

    final value = computation();
    _cache[key] = _MemoEntry(value, DateTime.now());
    return value;
  }

  void invalidate(String key) {
    _cache.remove(key);
  }

  void clear() {
    _cache.clear();
  }
}

class _MemoEntry<T> {
  final T value;
  final DateTime timestamp;

  _MemoEntry(this.value, this.timestamp);

  bool isExpired(Duration? ttl) {
    if (ttl == null) return false;
    return DateTime.now().difference(timestamp) > ttl;
  }
}

/// Performance Monitor
class PerformanceMonitor {
  static final Map<String, Stopwatch> _timers = {};

  static void start(String label) {
    _timers[label] = Stopwatch()..start();
  }

  static void stop(String label) {
    final timer = _timers[label];
    if (timer != null) {
      timer.stop();
      if (kDebugMode) {
        debugPrint('[$label] took ${timer.elapsedMilliseconds}ms');
      }
      _timers.remove(label);
    }
  }

  static T measure<T>(String label, T Function() fn) {
    start(label);
    try {
      return fn();
    } finally {
      stop(label);
    }
  }

  static Future<T> measureAsync<T>(String label, Future<T> Function() fn) async {
    start(label);
    try {
      return await fn();
    } finally {
      stop(label);
    }
  }
}

/// Widget Performance Wrapper
class PerformantWidget extends StatelessWidget {
  const PerformantWidget({
    super.key,
    required this.child,
    this.addRepaintBoundary = true,
    this.addAutomaticKeepAlive = false,
  });

  final Widget child;
  final bool addRepaintBoundary;
  final bool addAutomaticKeepAlive;

  @override
  Widget build(BuildContext context) {
    Widget result = child;

    if (addRepaintBoundary) {
      result = RepaintBoundary(child: result);
    }

    if (addAutomaticKeepAlive) {
      result = _KeepAliveWrapper(child: result);
    }

    return result;
  }
}

class _KeepAliveWrapper extends StatefulWidget {
  const _KeepAliveWrapper({required this.child});
  final Widget child;

  @override
  State<_KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<_KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// Batch Operations Manager
class BatchOperations {
  static Future<List<T>> parallel<T>(
    List<Future<T> Function()> operations, {
    int? maxConcurrent,
  }) async {
    if (maxConcurrent == null) {
      return Future.wait(operations.map((op) => op()));
    }

    final results = <T>[];
    final batches = _createBatches(operations, maxConcurrent);

    for (final batch in batches) {
      final batchResults = await Future.wait(batch.map((op) => op()));
      results.addAll(batchResults);
    }

    return results;
  }

  static List<List<T>> _createBatches<T>(List<T> items, int batchSize) {
    final batches = <List<T>>[];
    for (var i = 0; i < items.length; i += batchSize) {
      batches.add(
        items.sublist(i, (i + batchSize).clamp(0, items.length)),
      );
    }
    return batches;
  }
}

/// Memory Pressure Handler
class MemoryManager {
  static final _disposables = <WeakReference<Disposable>>[];

  static void register(Disposable disposable) {
    _disposables.add(WeakReference(disposable));
  }

  static void disposeAll() {
    for (final ref in _disposables) {
      ref.target?.dispose();
    }
    _disposables.clear();
  }

  static void cleanupExpired() {
    _disposables.removeWhere((ref) => ref.target == null);
  }
}

abstract class Disposable {
  void dispose();
}

/// Optimized Builder with Memoization
class MemoizedBuilder extends StatelessWidget {
  const MemoizedBuilder({
    super.key,
    required this.builder,
    this.dependencies = const [],
  });

  final Widget Function(BuildContext) builder;
  final List<Object?> dependencies;

  @override
  Widget build(BuildContext context) {
    return _MemoizedBuilderWidget(
      builder: builder,
      dependencies: dependencies,
    );
  }
}

class _MemoizedBuilderWidget extends StatefulWidget {
  const _MemoizedBuilderWidget({
    required this.builder,
    required this.dependencies,
  });

  final Widget Function(BuildContext) builder;
  final List<Object?> dependencies;

  @override
  State<_MemoizedBuilderWidget> createState() =>
      _MemoizedBuilderWidgetState();
}

class _MemoizedBuilderWidgetState extends State<_MemoizedBuilderWidget> {
  late Widget _cachedWidget;
  late List<Object?> _lastDependencies;

  @override
  void initState() {
    super.initState();
    _lastDependencies = widget.dependencies;
    _cachedWidget = widget.builder(context);
  }

  @override
  void didUpdateWidget(_MemoizedBuilderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEquals(_lastDependencies, widget.dependencies)) {
      _lastDependencies = widget.dependencies;
      _cachedWidget = widget.builder(context);
    }
  }

  bool _listEquals(List<Object?> a, List<Object?> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => _cachedWidget;
}

/// Frame Rate Monitor (Debug Only)
class FrameRateMonitor {
  static int _frameCount = 0;
  static DateTime _lastCheck = DateTime.now();
  static double _currentFPS = 0;

  static void init() {
    if (!kDebugMode) return;

    WidgetsBinding.instance.addPersistentFrameCallback((_) {
      _frameCount++;
      final now = DateTime.now();
      final elapsed = now.difference(_lastCheck);

      if (elapsed.inSeconds >= 1) {
        _currentFPS = _frameCount / elapsed.inSeconds;
        debugPrint('FPS: ${_currentFPS.toStringAsFixed(1)}');
        _frameCount = 0;
        _lastCheck = now;
      }
    });
  }

  static double get currentFPS => _currentFPS;
}

/// Chunk Processor for Large Data Sets
class ChunkProcessor<T> {
  static Future<void> process<T>(
    List<T> items,
    Future<void> Function(T) processor, {
    int chunkSize = 10,
    Duration delay = const Duration(milliseconds: 16),
  }) async {
    for (var i = 0; i < items.length; i += chunkSize) {
      final end = (i + chunkSize).clamp(0, items.length);
      final chunk = items.sublist(i, end);

      await Future.wait(chunk.map(processor));
      
      // Yield to other tasks
      if (i + chunkSize < items.length) {
        await Future.delayed(delay);
      }
    }
  }
}
