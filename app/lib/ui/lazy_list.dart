import 'package:material_ui/material_ui.dart';

import '../core/brand_system.dart';

/// Optimized Lazy Loading List
/// Provides efficient pagination with auto-loading on scroll

class LazyList<T> extends StatefulWidget {
  const LazyList({
    super.key,
    required this.itemBuilder,
    required this.onLoadMore,
    this.initialItems = const [],
    this.hasMore = true,
    this.isLoading = false,
    this.loadingIndicator,
    this.emptyWidget,
    this.errorWidget,
    this.separatorBuilder,
    this.padding,
    this.physics,
    this.controller,
    this.shrinkWrap = false,
    this.loadThreshold = 0.8,
  });

  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Future<void> Function() onLoadMore;
  final List<T> initialItems;
  final bool hasMore;
  final bool isLoading;
  final Widget? loadingIndicator;
  final Widget? emptyWidget;
  final Widget? errorWidget;
  final Widget Function(BuildContext, int)? separatorBuilder;
  final EdgeInsets? padding;
  final ScrollPhysics? physics;
  final ScrollController? controller;
  final bool shrinkWrap;
  final double loadThreshold;

  @override
  State<LazyList<T>> createState() => _LazyListState<T>();
}

class _LazyListState<T> extends State<LazyList<T>> {
  late ScrollController _controller;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? ScrollController();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    } else {
      _controller.removeListener(_onScroll);
    }
    super.dispose();
  }

  void _onScroll() {
    if (_isLoadingMore || !widget.hasMore || widget.isLoading) return;

    final maxScroll = _controller.position.maxScrollExtent;
    final currentScroll = _controller.position.pixels;
    final threshold = maxScroll * widget.loadThreshold;

    if (currentScroll >= threshold) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;

    setState(() => _isLoadingMore = true);
    try {
      await widget.onLoadMore();
    } finally {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialItems.isEmpty && !widget.isLoading) {
      return widget.emptyWidget ??
          Center(
            child: Padding(
              padding: EdgeInsets.all(BrandSpacing.xl),
              child: Text(
                'No items',
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: Theme.of(context).colorScheme.outline),
              ),
            ),
          );
    }

    return ListView.separated(
      controller: _controller,
      padding: widget.padding ?? EdgeInsets.all(BrandSpacing.md),
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      itemCount: widget.initialItems.length + (widget.hasMore ? 1 : 0),
      separatorBuilder:
          widget.separatorBuilder ??
          (context, index) => SizedBox(height: BrandSpacing.sm),
      itemBuilder: (context, index) {
        if (index < widget.initialItems.length) {
          return RepaintBoundary(
            child: widget.itemBuilder(
              context,
              widget.initialItems[index],
              index,
            ),
          );
        }

        // Loading indicator at the end
        return widget.loadingIndicator ??
            Center(
              child: Padding(
                padding: EdgeInsets.all(BrandSpacing.lg),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
            );
      },
    );
  }
}

/// Optimized Grid with Lazy Loading
class LazyGrid<T> extends StatefulWidget {
  const LazyGrid({
    super.key,
    required this.itemBuilder,
    required this.onLoadMore,
    required this.crossAxisCount,
    this.initialItems = const [],
    this.hasMore = true,
    this.isLoading = false,
    this.mainAxisSpacing = 16,
    this.crossAxisSpacing = 16,
    this.childAspectRatio = 1.0,
    this.loadingIndicator,
    this.emptyWidget,
    this.padding,
    this.physics,
    this.controller,
    this.loadThreshold = 0.8,
  });

  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final Future<void> Function() onLoadMore;
  final int crossAxisCount;
  final List<T> initialItems;
  final bool hasMore;
  final bool isLoading;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final double childAspectRatio;
  final Widget? loadingIndicator;
  final Widget? emptyWidget;
  final EdgeInsets? padding;
  final ScrollPhysics? physics;
  final ScrollController? controller;
  final double loadThreshold;

  @override
  State<LazyGrid<T>> createState() => _LazyGridState<T>();
}

class _LazyGridState<T> extends State<LazyGrid<T>> {
  late ScrollController _controller;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? ScrollController();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    } else {
      _controller.removeListener(_onScroll);
    }
    super.dispose();
  }

  void _onScroll() {
    if (_isLoadingMore || !widget.hasMore || widget.isLoading) return;

    final maxScroll = _controller.position.maxScrollExtent;
    final currentScroll = _controller.position.pixels;
    final threshold = maxScroll * widget.loadThreshold;

    if (currentScroll >= threshold) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;

    setState(() => _isLoadingMore = true);
    try {
      await widget.onLoadMore();
    } finally {
      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialItems.isEmpty && !widget.isLoading) {
      return widget.emptyWidget ??
          Center(
            child: Padding(
              padding: EdgeInsets.all(BrandSpacing.xl),
              child: Text(
                'No items',
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: Theme.of(context).colorScheme.outline),
              ),
            ),
          );
    }

    return GridView.builder(
      controller: _controller,
      padding: widget.padding ?? EdgeInsets.all(BrandSpacing.md),
      physics: widget.physics,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: widget.crossAxisCount,
        mainAxisSpacing: widget.mainAxisSpacing,
        crossAxisSpacing: widget.crossAxisSpacing,
        childAspectRatio: widget.childAspectRatio,
      ),
      itemCount: widget.initialItems.length + (widget.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < widget.initialItems.length) {
          return RepaintBoundary(
            child: widget.itemBuilder(
              context,
              widget.initialItems[index],
              index,
            ),
          );
        }

        // Loading indicator
        return widget.loadingIndicator ??
            Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            );
      },
    );
  }
}

/// Sliver Lazy List for CustomScrollView
class SliverLazyList<T> extends StatelessWidget {
  const SliverLazyList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.hasMore = false,
    this.isLoading = false,
    this.loadingIndicator,
    this.separatorBuilder,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;
  final bool hasMore;
  final bool isLoading;
  final Widget? loadingIndicator;
  final Widget Function(BuildContext, int)? separatorBuilder;

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index >= items.length * 2 - 1) {
            if (hasMore || isLoading) {
              return loadingIndicator ??
                  Center(
                    child: Padding(
                      padding: EdgeInsets.all(BrandSpacing.lg),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
            }
            return null;
          }

          final itemIndex = index ~/ 2;
          if (index.isOdd) {
            return separatorBuilder?.call(context, itemIndex) ??
                SizedBox(height: BrandSpacing.sm);
          }

          return RepaintBoundary(
            child: itemBuilder(context, items[itemIndex], itemIndex),
          );
        },
        childCount: items.length * 2 + (hasMore || isLoading ? 1 : 0),
        semanticIndexCallback: (widget, localIndex) {
          if (localIndex.isEven) {
            return localIndex ~/ 2;
          }
          return null;
        },
      ),
    );
  }
}
