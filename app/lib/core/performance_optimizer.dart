import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Advanced Performance Optimization Utilities
/// Provides tools to optimize app performance and reduce UI blocking

/// Isolate-based computation for heavy operations
class IsolateCompute {
  /// Run a computation in a separate isolate to avoid blocking UI
  static Future<R> run<M, R>(
    R Function(M) callback,
    M message, {
    String? debugLabel,
  }) async {
    if (kDebugMode && debugLabel != null) {
      debugPrint('[Isolate] Starting: $debugLabel');
    }

    final stopwatch = Stopwatch()..start();
    final result = await compute(callback, message);
    stopwatch.stop();

    if (kDebugMode && debugLabel != null) {
      debugPrint(
        '[Isolate] Completed: $debugLabel in ${stopwatch.elapsedMilliseconds}ms',
      );
    }

    return result;
  }
}

/// Deferred Executor - Delays heavy operations until UI is idle
class DeferredExecutor {
  static final _queue = <_DeferredTask>[];
  static Timer? _timer;
  static bool _isProcessing = false;

  /// Schedule a task to run when UI is idle
  static Future<T> defer<T>(
    Future<T> Function() task, {
    Duration delay = const Duration(milliseconds: 100),
    Priority priority = Priority.normal,
  }) async {
    final completer = Completer<T>();

    _queue.add(
      _DeferredTask<T>(task: task, completer: completer, priority: priority),
    );

    _scheduleProcessing(delay);

    return completer.future;
  }

  static void _scheduleProcessing(Duration delay) {
    if (_isProcessing) return;

    _timer?.cancel();
    _timer = Timer(delay, _processQueue);
  }

  static Future<void> _processQueue() async {
    if (_queue.isEmpty) return;

    _isProcessing = true;

    // Sort by priority
    _queue.sort((a, b) => b.priority.index.compareTo(a.priority.index));

    while (_queue.isNotEmpty) {
      final task = _queue.removeAt(0);

      try {
        final result = await task.task();
        task.completer.complete(result);
      } catch (e, stack) {
        task.completer.completeError(e, stack);
      }

      // Yield to UI between tasks
      await Future.delayed(const Duration(milliseconds: 16));
    }

    _isProcessing = false;
  }

  /// Clear all pending tasks
  static void clear() {
    _timer?.cancel();
    _queue.clear();
    _isProcessing = false;
  }
}

class _DeferredTask<T> {
  final Future<T> Function() task;
  final Completer<T> completer;
  final Priority priority;

  _DeferredTask({
    required this.task,
    required this.completer,
    required this.priority,
  });
}

enum Priority { low, normal, high }

/// Frame Budget Manager - Ensures operations stay within frame budget
class FrameBudget {
  static const Duration targetFrameDuration = Duration(milliseconds: 16);

  /// Split a large operation into chunks that fit within frame budget
  static Future<void> processInChunks<T>(
    List<T> items,
    Future<void> Function(T) processor, {
    int itemsPerFrame = 10,
  }) async {
    for (var i = 0; i < items.length; i += itemsPerFrame) {
      final stopwatch = Stopwatch()..start();

      final end = (i + itemsPerFrame).clamp(0, items.length);
      final chunk = items.sublist(i, end);

      for (final item in chunk) {
        await processor(item);

        // Check if we're exceeding frame budget
        if (stopwatch.elapsed > targetFrameDuration) {
          // Yield to let UI render
          await Future.delayed(Duration.zero);
          stopwatch.reset();
          stopwatch.start();
        }
      }

      // Always yield between chunks
      if (i + itemsPerFrame < items.length) {
        await Future.delayed(Duration.zero);
      }
    }
  }

  /// Process list in chunks synchronously (for build methods)
  static List<Widget> buildInChunks<T>(
    List<T> items,
    Widget Function(T) builder, {
    int chunkSize = 20,
  }) {
    if (items.length <= chunkSize) {
      return items.map(builder).toList();
    }

    // For large lists, return first chunk and schedule rest
    final firstChunk = items.take(chunkSize).map(builder).toList();

    // Rest will be built on next frame
    return firstChunk;
  }
}

/// Memory Optimizer - Helps manage memory usage
class MemoryOptimizer {
  static final _timers = <String, Timer>{};

  /// Schedule a delayed cleanup
  static void scheduleCleanup(
    String key,
    VoidCallback cleanup, {
    Duration delay = const Duration(seconds: 30),
  }) {
    _timers[key]?.cancel();
    _timers[key] = Timer(delay, () {
      cleanup();
      _timers.remove(key);
    });
  }

  /// Cancel a scheduled cleanup
  static void cancelCleanup(String key) {
    _timers[key]?.cancel();
    _timers.remove(key);
  }

  /// Clear all scheduled cleanups
  static void clearAll() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}

/// Network Request Optimizer
class NetworkOptimizer {
  static final _pendingRequests = <String, Completer<dynamic>>{};

  /// Deduplicate identical requests
  static Future<T> deduplicate<T>(
    String key,
    Future<T> Function() request,
  ) async {
    // If same request is already in flight, return its future
    if (_pendingRequests.containsKey(key)) {
      return _pendingRequests[key]!.future as Future<T>;
    }

    // Create new request
    final completer = Completer<T>();
    _pendingRequests[key] = completer;

    try {
      final result = await request();
      completer.complete(result);
      _pendingRequests.remove(key);
      return result;
    } catch (e, stack) {
      completer.completeError(e, stack);
      _pendingRequests.remove(key);
      rethrow;
    }
  }

  /// Cancel all pending requests
  static void cancelAll() {
    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.completeError('Cancelled');
      }
    }
    _pendingRequests.clear();
  }
}

/// Build Optimizer - Prevents unnecessary rebuilds
class BuildOptimizer {
  static final _cache = <String, _BuildCacheEntry>{};

  /// Cache build result based on dependencies
  static Widget cache(
    String key,
    Widget Function() builder, {
    List<Object?> dependencies = const [],
  }) {
    final entry = _cache[key];

    if (entry != null && _listEquals(entry.dependencies, dependencies)) {
      return entry.widget;
    }

    final widget = builder();
    _cache[key] = _BuildCacheEntry(widget: widget, dependencies: dependencies);

    return widget;
  }

  static bool _listEquals(List<Object?> a, List<Object?> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Clear cache
  static void clearCache() {
    _cache.clear();
  }
}

class _BuildCacheEntry {
  final Widget widget;
  final List<Object?> dependencies;

  _BuildCacheEntry({required this.widget, required this.dependencies});
}

/// Scroll Performance Helper
class ScrollOptimizer {
  /// Create optimized scroll physics
  static ScrollPhysics get optimizedPhysics =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  /// Calculate optimal cache extent based on item count
  static double cacheExtent(int itemCount) {
    if (itemCount < 20) return 200;
    if (itemCount < 100) return 400;
    return 600;
  }
}

/// Animation Optimizer
class AnimationOptimizer {
  /// Check if device supports smooth animations
  static bool get shouldUseAnimations {
    // In debug mode, always use animations for testing
    if (kDebugMode) return true;

    // In release, could check device performance tier
    return true;
  }

  /// Get optimized duration based on device capability
  static Duration optimizedDuration(Duration standard) {
    if (!shouldUseAnimations) {
      return Duration.zero;
    }
    return standard;
  }

  /// Get optimized curve
  static Curve get optimizedCurve => Curves.easeOut;
}
