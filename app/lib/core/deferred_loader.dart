import 'package:material_ui/material_ui.dart';
import '../core/brand_system.dart';

/// Deferred Loading Manager
/// Handles lazy loading of features and heavy widgets

class DeferredLoader {
  static final Map<String, Future<void>> _loadingFutures = {};

  /// Load a feature deferred
  static Future<T> load<T>(
    String key,
    Future<T> Function() loader, {
    Duration? timeout,
  }) async {
    if (!_loadingFutures.containsKey(key)) {
      _loadingFutures[key] = loader().then((_) {});
    }

    if (timeout != null) {
      await _loadingFutures[key]!.timeout(
        timeout,
        onTimeout: () => throw TimeoutException('Loading $key timed out'),
      );
    } else {
      await _loadingFutures[key];
    }

    return loader();
  }

  /// Check if a feature is already loaded
  static bool isLoaded(String key) {
    return _loadingFutures.containsKey(key);
  }

  /// Clear all cached loaders
  static void clearAll() {
    _loadingFutures.clear();
  }
}

/// Deferred Widget Wrapper
class DeferredWidget extends StatefulWidget {
  const DeferredWidget({
    super.key,
    required this.loader,
    required this.builder,
    this.placeholder,
    this.errorBuilder,
    this.loadingBuilder,
  });

  final Future<void> Function() loader;
  final Widget Function(BuildContext) builder;
  final Widget? placeholder;
  final Widget Function(BuildContext, Object)? errorBuilder;
  final Widget Function(BuildContext)? loadingBuilder;

  @override
  State<DeferredWidget> createState() => _DeferredWidgetState();
}

class _DeferredWidgetState extends State<DeferredWidget> {
  bool _isLoaded = false;
  bool _isLoading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isLoading || _isLoaded) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await widget.loader();
      if (mounted) {
        setState(() {
          _isLoaded = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.errorBuilder?.call(context, _error!) ??
          _DefaultErrorWidget(error: _error!, onRetry: _load);
    }

    if (!_isLoaded) {
      return widget.loadingBuilder?.call(context) ??
          widget.placeholder ??
          const _DefaultLoadingWidget();
    }

    return widget.builder(context);
  }
}

class _DefaultLoadingWidget extends StatelessWidget {
  const _DefaultLoadingWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(BrandSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            SizedBox(height: BrandSpacing.lg),
            Text(
              'Loading...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DefaultErrorWidget extends StatelessWidget {
  const _DefaultErrorWidget({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(BrandSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            SizedBox(height: BrandSpacing.lg),
            Text(
              'Failed to load',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
            SizedBox(height: BrandSpacing.sm),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: BrandSpacing.lg),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Visibility Detector - Load content when visible
class VisibilityLoader extends StatefulWidget {
  const VisibilityLoader({
    super.key,
    required this.child,
    this.onVisible,
    this.placeholder,
  });

  final Widget child;
  final VoidCallback? onVisible;
  final Widget? placeholder;

  @override
  State<VisibilityLoader> createState() => _VisibilityLoaderState();
}

class _VisibilityLoaderState extends State<VisibilityLoader> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: widget.key ?? UniqueKey(),
      onVisibilityChanged: (info) {
        if (!_isVisible && info.visibleFraction > 0.1) {
          setState(() => _isVisible = true);
          widget.onVisible?.call();
        }
      },
      child: _isVisible ? widget.child : (widget.placeholder ?? const SizedBox()),
    );
  }
}

/// Simple Visibility Detector
class VisibilityDetector extends StatefulWidget {
  const VisibilityDetector({
    super.key,
    required this.child,
    required this.onVisibilityChanged,
  });

  final Widget child;
  final Function(VisibilityInfo) onVisibilityChanged;

  @override
  State<VisibilityDetector> createState() => _VisibilityDetectorState();
}

class _VisibilityDetectorState extends State<VisibilityDetector> {
  @override
  Widget build(BuildContext context) {
    // Simplified version - in production use visibility_detector package
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onVisibilityChanged(VisibilityInfo(1.0));
    });
    return widget.child;
  }
}

class VisibilityInfo {
  final double visibleFraction;
  VisibilityInfo(this.visibleFraction);
}

/// Timeout Exception
class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);

  @override
  String toString() => message;
}
