import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api_cache.dart';
import '../core/obj.dart';
import '../core/theme.dart';
import 'kit.dart';

/// Loads one API answer, with skeleton, error + retry and pull to refresh.
class Loader extends StatefulWidget {
  const Loader({
    super.key,
    required this.load,
    required this.builder,
    this.skeletonRows = 3, // تقليل من 6 إلى 3
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 32),
    this.cache = false, // إضافة cache option
    this.cacheKey,
  });
  final Future<Obj> Function() load;
  final Widget Function(BuildContext, Obj, Future<void> Function() reload)
  builder;
  final int skeletonRows;
  final EdgeInsets padding;
  final bool cache;
  final String? cacheKey;
  @override
  State<Loader> createState() => LoaderState();
}

class LoaderState extends State<Loader> {
  Obj? data;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadWithCache();
  }

  Future<void> _loadWithCache() async {
    // محاولة تحميل من الـ cache أولاً
    if (widget.cache && widget.cacheKey != null) {
      final cachedData = await ApiCache.I.get(widget.cacheKey!);
      if (cachedData != null) {
        if (mounted) {
          setState(() {
            data = Obj(cachedData);
          });
        }
        // تحديث في الخلفية
        _fetchFresh(silent: true);
        return;
      }
    }
    await reload();
  }

  Future<void> _fetchFresh({bool silent = false}) async {
    try {
      final d = await widget.load();
      if (mounted) {
        setState(() {
          data = d;
          error = null;
        });
        // حفظ في الـ cache
        if (widget.cache && widget.cacheKey != null) {
          ApiCache.I.set(widget.cacheKey!, d.j);
        }
      }
    } on ApiError catch (e) {
      if (mounted && !silent) {
        setState(() => error = e.message);
      }
    }
  }

  /// Force refresh (invalidates cache) - for use after mutations or pull-to-refresh
  Future<void> reload() async {
    // Invalidate cache if exists
    if (widget.cache && widget.cacheKey != null) {
      await ApiCache.I.remove(widget.cacheKey!);
    }

    try {
      final d = await widget.load();
      if (mounted) {
        setState(() {
          data = d;
          error = null;
        });

        // Save to cache
        if (widget.cache && widget.cacheKey != null) {
          ApiCache.I.set(widget.cacheKey!, d.j);
        }
      }
    } on ApiError catch (e) {
      if (mounted) {
        setState(() => error = e.message);
      }
    }
  }

  /// Update UI with new data (for background refresh without full reload)
  void updateData(Obj newData) {
    if (mounted) {
      setState(() {
        data = newData;
        error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show skeleton only on initial load
    if (data == null && error == null) {
      return ListView(
        padding: widget.padding,
        children: [
          // Skeleton أخف وأسرع
          Skeleton(rows: widget.skeletonRows),
        ],
      );
    }

    if (data == null) {
      return ListView(
        padding: widget.padding,
        children: [
          ErrorState(
            error!,
            onRetry: () {
              setState(() => error = null);
              reload();
            },
          ),
        ],
      );
    }

    return RefreshIndicator(
      color: context.ci.brand,
      backgroundColor: context.ci.surface,
      onRefresh: reload,
      child: _scrollable(widget.builder(context, data!, reload)),
    );
  }

  /// Screens may return a plain Column: give it the page padding and pull-to-refresh scrolling.
  Widget _scrollable(Widget child) {
    if (child is ScrollView) return child;
    return ListView(
      padding: widget.padding,
      physics: const AlwaysScrollableScrollPhysics(),
      shrinkWrap: true,
      children: [child],
    );
  }
}

/// A paged list from an endpoint that answers { data: [...], meta: {current_page, last_page} }.
class PagedList extends StatefulWidget {
  const PagedList({
    super.key,
    required this.path,
    required this.item,
    this.query = const {},
    this.empty = 'مفيش حاجة هنا',
    this.emptyIcon = 'check',
    this.header,
    this.search = true,
    this.searchHint = 'دوّر...',
    this.separator = 10,
  });
  final String path;
  final Map<String, dynamic> query;
  final Widget Function(BuildContext, Obj) item;
  final String empty, emptyIcon, searchHint;
  final Widget? header;
  final bool search;
  final double separator;
  @override
  State<PagedList> createState() => PagedListState();
}

class PagedListState extends State<PagedList> {
  final items = <Obj>[];
  int page = 0, last = 1, total = 0;
  bool loading = false;
  String? error;
  String q = '';
  Timer? _deb;
  final _scroll = ScrollController();

  // Performance: Track if we're already loading more
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    // تحميل أول صفحة فوراً
    _loadFirstPage();
    _scroll.addListener(_onScroll);
  }

  /// Performance: Debounced scroll listener
  void _onScroll() {
    // Load more قبل الوصول للنهاية بـ 200px
    if (!_isLoadingMore &&
        _scroll.position.pixels > _scroll.position.maxScrollExtent - 200) {
      _isLoadingMore = true;
      more().then((_) => _isLoadingMore = false);
    }
  }

  Future<void> _loadFirstPage() async {
    // تحميل أسرع للصفحة الأولى
    setState(() => loading = true);
    try {
      final queryParams = {
        ...widget.query,
        'page': 1,
        if (q.isNotEmpty) 'q': q,
      };

      if (kDebugMode) {
        print('📡 [PagedList] Loading first page: ${widget.path}');
        print('   Query params: $queryParams');
      }

      final r = await Api.I.get(widget.path, queryParams);

      if (kDebugMode) {
        print('✅ [PagedList] Received ${r.l('data').length} items');
      }

      if (mounted) {
        setState(() {
          items.addAll(r.l('data'));
          page = r.o('meta').i('current_page');
          last = r.o('meta').i('last_page');
          total = r.o('meta').i('total');
          loading = false;
        });
      }
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    }
  }

  @override
  void didUpdateWidget(PagedList oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if path or query changed
    final pathChanged = oldWidget.path != widget.path;
    final queryChanged = _hasQueryChanged(oldWidget.query, widget.query);

    if (kDebugMode) {
      print('🔄 [PagedList] didUpdateWidget');
      print(
        '   Path changed: $pathChanged (${oldWidget.path} → ${widget.path})',
      );
      print('   Query changed: $queryChanged');
      print('   Old query: ${oldWidget.query}');
      print('   New query: ${widget.query}');
    }

    if (pathChanged || queryChanged) {
      // Cancel any pending debounce timers
      _deb?.cancel();

      // Refresh immediately with visual feedback
      refresh();
    }
  }

  /// Deep comparison of query maps for accurate change detection
  bool _hasQueryChanged(
    Map<String, dynamic> oldQuery,
    Map<String, dynamic> newQuery,
  ) {
    // Quick length check
    if (oldQuery.length != newQuery.length) return true;

    // Deep equality check
    return !oldQuery.keys.every(
      (key) => newQuery.containsKey(key) && oldQuery[key] == newQuery[key],
    );
  }

  @override
  void dispose() {
    _deb?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    // Clear state immediately for instant visual feedback
    if (mounted) {
      setState(() {
        page = 0;
        last = 1;
        items.clear();
        error = null;
        loading = true;
      });
    }

    // Fetch new data
    await more(force: true);
  }

  Future<void> more({bool force = false}) async {
    if (loading || (!force && page >= last)) return;
    setState(() => loading = true);

    final queryToSend = {
      ...widget.query,
      'page': page + 1,
      if (q.isNotEmpty) 'q': q,
    };

    try {
      final r = await Api.I.get(widget.path, queryToSend);
      final meta = r.o('meta');
      final data = r.l('data');

      if (!mounted) return;
      setState(() {
        items.addAll(data);
        page = meta.i('current_page', page + 1);
        last = meta.i('last_page', page);
        total = meta.i('total', items.length);
      });
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Performance: Use const widgets where possible
    const searchPadding = EdgeInsets.only(bottom: 12);
    const skeletonRows = 5;

    final children = <Widget>[
      if (widget.search)
        Padding(
          padding: searchPadding,
          child: CommandField(
            hint: widget.searchHint,
            onChanged: (v) {
              _deb?.cancel();
              _deb = Timer(const Duration(milliseconds: 350), () {
                q = v.trim();
                refresh();
              });
            },
          ),
        ),
      if (widget.header != null) widget.header!,
    ];

    // Performance: Build body widget once
    final Widget body;
    if (items.isEmpty && loading) {
      body = const Skeleton(rows: skeletonRows);
    } else if (items.isEmpty && error != null) {
      body = ErrorState(error!, onRetry: refresh);
    } else if (items.isEmpty) {
      body = EmptyState(
        q.isEmpty ? widget.empty : 'مفيش نتايج لـ "$q"',
        icon: q.isEmpty ? widget.emptyIcon : 'search',
      );
    } else {
      body = const SizedBox.shrink();
    }

    return RefreshIndicator(
      color: context.ci.brand,
      backgroundColor: context.ci.surface,
      onRefresh: refresh,
      child: ListView.separated(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount:
            children.length +
            1 +
            items.length +
            (loading && items.isNotEmpty ? 1 : 0),
        separatorBuilder: (_, i) =>
            SizedBox(height: i < children.length ? 0 : widget.separator),
        itemBuilder: (c, i) {
          if (i < children.length) {
            return children[i];
          }
          if (i == children.length) {
            return items.isEmpty ? body : const SizedBox.shrink();
          }
          final k = i - children.length - 1;
          if (k >= items.length) {
            // Performance: Use const loading indicator
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          // Performance: Use RepaintBoundary for list items
          return RepaintBoundary(child: widget.item(c, items[k]));
        },
      ),
    );
  }
}

/// The brand's command-bar search: "> " prompt and a blinking caret when empty.
class CommandField extends StatefulWidget {
  const CommandField({
    super.key,
    this.hint = 'دوّر...',
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.controller,
  });
  final String hint;
  final ValueChanged<String>? onChanged, onSubmitted;
  final bool autofocus;
  final TextEditingController? controller;
  @override
  State<CommandField> createState() => _CommandFieldState();
}

class _CommandFieldState extends State<CommandField> {
  late final c = widget.controller ?? TextEditingController();
  final focus = FocusNode();
  @override
  void initState() {
    super.initState();
    c.addListener(() => setState(() {}));
    focus.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final active = focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: context.ci.sunken,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? context.ci.brand : context.ci.line,
          width: active ? 1.4 : 1,
        ),
      ),
      child: Row(
        children: [
          Text(
            '>',
            style: mono(
              context,
              size: 15,
              color: context.ci.brand,
              w: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: [
                if (c.text.isEmpty && !active)
                  Row(
                    children: [
                      Text(
                        widget.hint,
                        style: context.tt.bodyMedium!.copyWith(
                          color: context.ci.subtle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Caret(height: 15, width: 7),
                    ],
                  ),
                TextField(
                  controller: c,
                  focusNode: focus,
                  autofocus: widget.autofocus,
                  textInputAction: TextInputAction.search,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  style: context.tt.bodyMedium,
                  cursorColor: context.ci.brand,
                  cursorWidth: 7,
                  decoration: const InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          if (c.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                c.clear();
                widget.onChanged?.call('');
              },
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: context.ci.subtle,
              ),
            ),
        ],
      ),
    );
  }
}

/// Page with the brand header: mono eyebrow over a big title.
class CiPage extends StatelessWidget {
  const CiPage({
    super.key,
    required this.title,
    this.eyebrow,
    required this.body,
    this.actions = const [],
    this.fab,
    this.bottom,
    this.back = true,
  });
  final String title;
  final String? eyebrow;
  final Widget body;
  final List<Widget> actions;
  final Widget? fab;
  final PreferredSizeWidget? bottom;
  final bool back;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: back,
      toolbarHeight: eyebrow == null ? 60 : 70,
      titleSpacing: back ? 0 : 20,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            Eyebrow(eyebrow!),
            const SizedBox(height: 4),
          ],
          Text(
            title,
            style: context.tt.titleLarge!.copyWith(fontSize: 19),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: [...actions, const SizedBox(width: 8)],
      bottom: bottom,
      shape: Border(bottom: BorderSide(color: context.ci.line)),
    ),
    floatingActionButton: fab,
    body: SafeArea(top: false, child: body),
  );
}
