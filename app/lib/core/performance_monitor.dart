import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

/// Performance monitoring utilities for production debugging
/// Tracks frame times, widget rebuilds, and performance metrics
class PerformanceMonitor {
  PerformanceMonitor._();
  static final PerformanceMonitor instance = PerformanceMonitor._();

  final Map<String, _PerformanceMetric> _metrics = {};
  final List<Duration> _frameTimes = [];
  static const int _maxFrameSamples = 60; // Track last 60 frames

  bool _isMonitoring = false;
  Timer? _reportTimer;

  /// Start performance monitoring
  void start() {
    if (_isMonitoring) return;
    _isMonitoring = true;

    // Monitor frame times
    SchedulerBinding.instance.addTimingsCallback(_onFrameTiming);

    // Report metrics every 10 seconds in debug mode
    if (kDebugMode) {
      _reportTimer = Timer.periodic(const Duration(seconds: 10), (_) {
        _reportMetrics();
      });
    }

    debugPrint('[PerformanceMonitor] Started monitoring');
  }

  /// Stop performance monitoring
  void stop() {
    if (!_isMonitoring) return;
    _isMonitoring = false;

    _reportTimer?.cancel();
    _reportTimer = null;

    debugPrint('[PerformanceMonitor] Stopped monitoring');
  }

  /// Track an operation's performance
  Future<T> track<T>(String name, Future<T> Function() operation) async {
    final stopwatch = Stopwatch()..start();

    // Timeline event for Flutter DevTools
    developer.Timeline.startSync(name);

    try {
      final result = await operation();
      stopwatch.stop();
      developer.Timeline.finishSync();

      _recordMetric(name, stopwatch.elapsed);

      final ms = stopwatch.elapsedMilliseconds;
      if (kDebugMode) {
        // Different thresholds for different operations
        final threshold = name.contains('prefetch') ? 1000 : 100;
        if (ms > threshold) {
          debugPrint('⚠️ [Performance] $name took ${ms}ms');
        } else if (ms > 50) {
          debugPrint('ℹ️ [Performance] $name took ${ms}ms');
        }
      }

      return result;
    } catch (e) {
      stopwatch.stop();
      developer.Timeline.finishSync();
      _recordMetric('$name:error', stopwatch.elapsed);
      rethrow;
    }
  }

  /// Track a synchronous operation
  T trackSync<T>(String name, T Function() operation) {
    final stopwatch = Stopwatch()..start();

    try {
      final result = operation();
      stopwatch.stop();

      _recordMetric(name, stopwatch.elapsed);

      if (kDebugMode && stopwatch.elapsedMilliseconds > 50) {
        debugPrint(
          '⚠️ [Performance] $name took ${stopwatch.elapsedMilliseconds}ms',
        );
      }

      return result;
    } catch (e) {
      stopwatch.stop();
      _recordMetric('$name:error', stopwatch.elapsed);
      rethrow;
    }
  }

  /// Record a metric
  void _recordMetric(String name, Duration duration) {
    final metric = _metrics.putIfAbsent(name, () => _PerformanceMetric(name));

    metric.record(duration);
  }

  /// Frame timing callback
  void _onFrameTiming(List<FrameTiming> timings) {
    if (!_isMonitoring) return;

    for (final timing in timings) {
      final frameDuration = timing.totalSpan;
      _frameTimes.add(frameDuration);

      // Keep only recent samples
      if (_frameTimes.length > _maxFrameSamples) {
        _frameTimes.removeAt(0);
      }

      // Warn about dropped frames with detailed info
      if (kDebugMode) {
        final ms = frameDuration.inMilliseconds;
        if (ms > 100) {
          // Severe drop
          final fps = 1000 / ms;
          debugPrint(
            '⛔ [Performance] SEVERE Frame drop: ${ms}ms (${fps.toStringAsFixed(1)} FPS)',
          );
          debugPrint(
            '   Build: ${timing.buildDuration.inMilliseconds}ms, '
            'Raster: ${timing.rasterDuration.inMilliseconds}ms',
          );
        } else if (ms > 32) {
          // Major drop (<30 FPS)
          final fps = 1000 / ms;
          debugPrint(
            '⚠️ [Performance] Frame drop: ${ms}ms (${fps.toStringAsFixed(1)} FPS)',
          );
        } else if (ms > 16) {
          // Minor drop (<60 FPS)
          final fps = 1000 / ms;
          debugPrint(
            '⚡ [Performance] Frame drop: ${ms}ms (${fps.toStringAsFixed(1)} FPS)',
          );
        }
      }
    }
  }

  /// Report collected metrics
  void _reportMetrics() {
    if (_metrics.isEmpty && _frameTimes.isEmpty) return;

    debugPrint('\n📊 [Performance Report]');

    // Frame metrics
    if (_frameTimes.isNotEmpty) {
      final avgFrameTime =
          _frameTimes.fold<int>(
            0,
            (sum, duration) => sum + duration.inMilliseconds,
          ) /
          _frameTimes.length;

      final maxFrameTime = _frameTimes.fold<Duration>(
        Duration.zero,
        (max, duration) => duration > max ? duration : max,
      );

      final avgFps = 1000 / avgFrameTime;

      debugPrint(
        '  Frames: avg ${avgFrameTime.toStringAsFixed(1)}ms (${avgFps.toStringAsFixed(1)} FPS)',
      );
      debugPrint('  Worst: ${maxFrameTime.inMilliseconds}ms');
    }

    // Operation metrics
    if (_metrics.isNotEmpty) {
      debugPrint('  Operations:');
      final sortedMetrics = _metrics.values.toList()
        ..sort((a, b) => b.average.compareTo(a.average));

      for (final metric in sortedMetrics.take(10)) {
        debugPrint(
          '    ${metric.name}: ${metric.average.toStringAsFixed(1)}ms avg, '
          '${metric.max}ms max (${metric.count} calls)',
        );
      }
    }

    debugPrint('');
  }

  /// Get current FPS
  double get currentFps {
    if (_frameTimes.isEmpty) return 60.0;

    final avgFrameTime =
        _frameTimes.fold<int>(
          0,
          (sum, duration) => sum + duration.inMilliseconds,
        ) /
        _frameTimes.length;

    return 1000 / avgFrameTime;
  }

  /// Get metrics for a specific operation
  _PerformanceMetric? getMetric(String name) => _metrics[name];

  /// Clear all metrics
  void clear() {
    _metrics.clear();
    _frameTimes.clear();
    debugPrint('[PerformanceMonitor] Metrics cleared');
  }
}

/// Internal class to track performance metrics
class _PerformanceMetric {
  _PerformanceMetric(this.name);

  final String name;
  final List<Duration> _samples = [];
  static const int _maxSamples = 100;

  int _count = 0;
  int _totalMs = 0;
  int _maxMs = 0;
  int _minMs = 999999;

  void record(Duration duration) {
    final ms = duration.inMilliseconds;

    _count++;
    _totalMs += ms;
    _maxMs = ms > _maxMs ? ms : _maxMs;
    _minMs = ms < _minMs ? ms : _minMs;

    _samples.add(duration);
    if (_samples.length > _maxSamples) {
      _samples.removeAt(0);
    }
  }

  int get count => _count;
  double get average => _count > 0 ? _totalMs / _count : 0;
  int get max => _maxMs;
  int get min => _minMs;
}

/// Widget to display performance overlay in debug mode
class PerformanceOverlay extends StatefulWidget {
  const PerformanceOverlay({
    super.key,
    required this.child,
    this.enabled = kDebugMode,
  });

  final Widget child;
  final bool enabled;

  @override
  State<PerformanceOverlay> createState() => _PerformanceOverlayState();
}

class _PerformanceOverlayState extends State<PerformanceOverlay> {
  Timer? _timer;
  double _fps = 60.0;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      PerformanceMonitor.instance.start();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) {
          setState(() {
            _fps = PerformanceMonitor.instance.currentFps;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          widget.child,
          Positioned(
            top: 50,
            right: 10,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _fps < 50 ? Colors.red : Colors.green,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${_fps.toStringAsFixed(1)} FPS',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mixin for widgets that want to track rebuild count
mixin RebuildTracker on StatelessWidget {
  static final Map<String, int> _rebuildCounts = {};

  void trackRebuild(String name) {
    _rebuildCounts[name] = (_rebuildCounts[name] ?? 0) + 1;

    if (kDebugMode && _rebuildCounts[name]! % 10 == 0) {
      debugPrint('🔄 [Rebuild] $name rebuilt ${_rebuildCounts[name]} times');
    }
  }
}

/// Timeline event for performance profiling
class PerformanceEvent {
  static void start(String name) {
    developer.Timeline.startSync(name);
  }

  static void finish() {
    developer.Timeline.finishSync();
  }

  static T track<T>(String name, T Function() operation) {
    start(name);
    try {
      return operation();
    } finally {
      finish();
    }
  }

  static Future<T> trackAsync<T>(
    String name,
    Future<T> Function() operation,
  ) async {
    start(name);
    try {
      return await operation();
    } finally {
      finish();
    }
  }
}
