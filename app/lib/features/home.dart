import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api_cache.dart';
import '../core/fmt.dart' as f;
import '../core/labels.dart';
import '../core/obj.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../ui/data.dart';
import '../ui/kit.dart';
import 'hr.dart' show PunchCard;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _hello() {
    final h = DateTime.now().hour;
    return h < 12 ? 'صباح الخير' : (h < 18 ? 'مساء النور' : 'مساء الخير');
  }

  // Background refresh with UI update
  void _refreshInBackground(BuildContext context) {
    Future.delayed(Duration.zero, () async {
      try {
        final h = await Api.I.get('home');
        await ApiCache.I.set(
          CacheKeys.home(),
          h.j,
          ttl: const Duration(minutes: 2),
        );
        
        // Update UI with fresh data if still mounted
        if (context.mounted) {
          final loaderState = context.findAncestorStateOfType<LoaderState>();
          loaderState?.updateData(h);
        }
      } catch (_) {
        // Silent fail - cached data is already shown
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Session.I;
    return Scaffold(
      backgroundColor: context.ci.bg,
      body: SafeArea(
        bottom: false,
        child: Loader(
          load: () async {
            // Try cache first (instant load)
            final cached = await ApiCache.I.get(CacheKeys.home());
            if (cached != null) {
              final h = Obj.of(cached);
              s.setBadges(
                notices: h.i('notifications_unread'),
                chat: h.i('chat_unread'),
              );
              // Refresh in background and update UI
              _refreshInBackground(context);
              return h;
            }

            // No cache: fetch fresh data
            final h = await Api.I.get('home');
            s.setBadges(
              notices: h.i('notifications_unread'),
              chat: h.i('chat_unread'),
            );
            
            // Cache for 2 minutes
            await ApiCache.I.set(
              CacheKeys.home(),
              h.j,
              ttl: const Duration(minutes: 2),
            );
            
            return h;
          },
          padding: const EdgeInsets.fromLTRB(16, 80, 16, 32),
          builder: (context, h, reload) => ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 40),
            physics: const BouncingScrollPhysics(),
            children: [
              // Premium Header
              _PremiumHeader(
                greeting: _hello(),
                name: s.firstName,
                date: f.dateLong(DateTime.now()),
                notificationsBadge: h.i('notifications_unread'),
                onSearchTap: () => context.push('/search'),
                onNotificationsTap: () async {
                  await context.push('/notifications');
                  reload();
                },
              ),

              const SizedBox(height: 24),

              // Premium Sentence Card
              _PremiumSentence(h.s('sentence')),

              // Attendance Card
              if (h.has('attendance')) ...[
                const SizedBox(height: 20),
                _PremiumCardWrapper(
                  child: PunchCard(today: h.o('attendance'), onDone: reload),
                ),
              ],

              // Tasks Section
              if (h.has('tasks')) ..._premiumTasks(context, h.o('tasks')),

              // Approvals Alert
              if (h.i('approvals') > 0) ...[
                const SizedBox(height: 18),
                _PremiumApprovalsAlert(
                  count: h.i('approvals'),
                  onTap: () => context.push('/hr/leaves'),
                ),
              ],

              // Tickets Section
              if (h.has('tickets')) ..._premiumTickets(context, h.o('tickets')),

              // Activities Section
              if (h.l('activities').isNotEmpty)
                ..._premiumActivities(context, h.l('activities')),

              // Pipeline Section
              if (h.l('pipeline').isNotEmpty)
                ..._premiumPipeline(context, h.l('pipeline')),

              // Invoices Section
              if (h.has('invoices'))
                ..._premiumInvoices(context, h.o('invoices')),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _premiumTasks(BuildContext c, Obj t) => [
    const SizedBox(height: 24),
    _PremiumSectionHeader(
      icon: Icons.task_alt_rounded,
      iconColor: c.ci.brand,
      title: 'مهامي',
      action: 'عرض الكل',
      onAction: () => c.go('/tasks'),
    ),
    const SizedBox(height: 16),
    _PremiumKpiGrid(
      items: [
        _KpiData(
          label: 'مفتوحة',
          value: '${t.i('open')}',
          icon: Icons.folder_open_rounded,
          color: c.ci.brand,
        ),
        _KpiData(
          label: 'متأخرة',
          value: '${t.i('late')}',
          icon: Icons.schedule_rounded,
          color: c.ci.danger,
          highlight: t.i('late') > 0,
        ),
        _KpiData(
          label: 'النهارده',
          value: '${t.i('today')}',
          icon: Icons.today_rounded,
          color: c.ci.attn,
          highlight: t.i('today') > 0,
        ),
        _KpiData(
          label: 'مراجعة',
          value: '${t.i('review')}',
          icon: Icons.rate_review_rounded,
          color: c.ci.info,
        ),
      ],
    ),
    const SizedBox(height: 16),
    if (t.l('next').isEmpty)
      const _PremiumEmptyState(
        icon: Icons.check_circle_rounded,
        message: 'مفيش مهام مفتوحة 👌',
        color: null,
      )
    else
      for (final x in t.l('next'))
        Padding(padding: const EdgeInsets.only(bottom: 12), child: TaskTile(x)),
  ];

  List<Widget> _premiumTickets(BuildContext c, Obj t) => [
    const SizedBox(height: 24),
    _PremiumSectionHeader(
      icon: Icons.support_agent_rounded,
      iconColor: c.ci.info,
      title: 'الدعم الفني',
      count: t.i('open'),
      action: 'عرض الكل',
      onAction: () => c.push('/tickets'),
    ),
    if (t.i('late') > 0) ...[
      const SizedBox(height: 14),
      _PremiumBanner(
        icon: Icons.access_time_filled_rounded,
        message: '${t.i('late')} تذكرة عدّت وقت الرد',
        color: c.ci.danger,
      ),
    ],
    const SizedBox(height: 14),
    for (final x in t.l('next'))
      Padding(padding: const EdgeInsets.only(bottom: 12), child: TicketTile(x)),
  ];

  List<Widget> _premiumActivities(BuildContext c, List<Obj> a) => [
    const SizedBox(height: 24),
    _PremiumSectionHeader(
      icon: Icons.event_rounded,
      iconColor: c.ci.success,
      title: 'مواعيد النهارده',
      action: 'الأجندة',
      onAction: () => c.push('/activities'),
    ),
    const SizedBox(height: 14),
    _PremiumActivitiesCard(activities: a),
  ];

  List<Widget> _premiumPipeline(BuildContext c, List<Obj> st) {
    final open = st
        .where((s) => s.s('code') != 'won' && s.s('code') != 'lost')
        .toList();
    final max = open.fold<double>(
      1,
      (m, s) => s.d('value') > m ? s.d('value') : m,
    );
    final total = open.fold<double>(0, (m, s) => m + s.d('value'));
    return [
      const SizedBox(height: 24),
      _PremiumSectionHeader(
        icon: Icons.trending_up_rounded,
        iconColor: c.ci.success,
        title: 'المبيعات',
        action: 'Pipeline',
        onAction: () => c.push('/leads'),
      ),
      const SizedBox(height: 14),
      _PremiumPipelineCard(
        total: total,
        stages: open,
        maxValue: max,
        onTap: () => c.push('/leads'),
      ),
    ];
  }

  List<Widget> _premiumInvoices(BuildContext c, Obj i) => [
    const SizedBox(height: 24),
    _PremiumSectionHeader(
      icon: Icons.receipt_long_rounded,
      iconColor: c.ci.attn,
      title: 'الفلوس',
      action: 'الفواتير',
      onAction: () => c.push('/invoices'),
    ),
    const SizedBox(height: 16),
    _PremiumKpiGrid(
      items: [
        _KpiData(
          label: 'مستحق',
          value: f.money(i.d('due'), short: true),
          icon: Icons.payments_rounded,
          color: c.ci.brand,
        ),
        _KpiData(
          label: 'متأخر',
          value: f.money(i.d('overdue'), short: true),
          icon: Icons.warning_rounded,
          color: c.ci.danger,
          highlight: i.d('overdue') > 0,
        ),
        _KpiData(
          label: 'فواتير',
          value: '${i.i('count')}',
          icon: Icons.description_rounded,
          color: c.ci.info,
        ),
      ],
    ),
    if (i.i('reported') > 0) ...[
      const SizedBox(height: 14),
      _PremiumBanner(
        icon: Icons.notifications_active_rounded,
        message: '${i.i('reported')} عميل بلّغ إنه دفع، محتاج تأكيد',
        color: c.ci.attn,
      ),
    ],
  ];
}

/* ================================================================== Premium Home Widgets */

/// Premium header with glassmorphism
class _PremiumHeader extends StatelessWidget {
  const _PremiumHeader({
    required this.greeting,
    required this.name,
    required this.date,
    required this.notificationsBadge,
    required this.onSearchTap,
    required this.onNotificationsTap,
  });

  final String greeting;
  final String name;
  final String date;
  final int notificationsBadge;
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date with premium badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        context.ci.brand.withOpacity(0.15),
                        context.ci.brand.withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: context.ci.brand.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: context.ci.brand.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.calendar_today_rounded,
                          size: 11,
                          color: context.ci.brand,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        date,
                        style: context.tt.labelSmall?.copyWith(
                          color: context.ci.brand,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Greeting - premium typography
                Text(
                  greeting,
                  style: context.tt.titleMedium?.copyWith(
                    color: context.ci.muted,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                // Name - bold & prominent
                Text(
                  name,
                  style: context.tt.headlineLarge?.copyWith(
                    color: context.ci.ink,  // Explicit color for maximum contrast
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    letterSpacing: -0.8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Action buttons with glassmorphism
          _PremiumActionButton(icon: Icons.search_rounded, onTap: onSearchTap),
          const SizedBox(width: 10),
          _PremiumActionButton(
            icon: Icons.notifications_rounded,
            badge: notificationsBadge,
            onTap: onNotificationsTap,
          ),
        ],
      ),
    );
  }
}

/// Premium action button with glassmorphism
class _PremiumActionButton extends StatelessWidget {
  const _PremiumActionButton({
    required this.icon,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.ci.surface,
                  context.ci.sunken.withOpacity(0.6),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.ci.line.withOpacity(0.5),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.ci.sunken.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 24, color: context.ci.ink),
                if (badge > 0)
                  Positioned(
                    top: 11,
                    right: 11,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            context.ci.brand,
                            context.ci.brand.withOpacity(0.85),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: context.ci.surface, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: context.ci.brand.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          badge > 9 ? '9+' : '$badge',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: badge > 9 ? 9 : 10,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium sentence card with glassmorphism and animations
class _PremiumSentence extends StatelessWidget {
  const _PremiumSentence(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.ci.brandSoft.withOpacity(0.4),
                context.ci.brandSoft.withOpacity(0.15),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: context.ci.brand.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: context.ci.brand.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Animated background effect
                Positioned(
                  top: -50,
                  right: -50,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          context.ci.brand.withOpacity(0.1),
                          context.ci.brand.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Brand stripe with glow
                      Container(
                        width: 5,
                        height: 70,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              context.ci.brand,
                              context.ci.brand.withOpacity(0.5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(3),
                          boxShadow: [
                            BoxShadow(
                              color: context.ci.brand.withOpacity(0.5),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                      // Content
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 24, 20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      context.ci.brand.withOpacity(0.2),
                                      context.ci.brand.withOpacity(0.1),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '>',
                                  style: mono(
                                    context,
                                    size: 18,
                                    color: context.ci.brand,
                                    w: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: text,
                                            style: context.tt.bodyLarge
                                                ?.copyWith(
                                                  height: 1.7,
                                                  fontWeight: FontWeight.w500,
                                                  letterSpacing: -0.1,
                                                ),
                                          ),
                                          const WidgetSpan(
                                            alignment:
                                                PlaceholderAlignment.middle,
                                            child: Padding(
                                              padding:
                                                  EdgeInsetsDirectional.only(
                                                    start: 8,
                                                  ),
                                              child: Caret(height: 18),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium section header with enhanced styling
class _PremiumSectionHeader extends StatelessWidget {
  const _PremiumSectionHeader({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.count,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final int? count;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  iconColor.withOpacity(0.2),
                  iconColor.withOpacity(0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: iconColor.withOpacity(0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: iconColor.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, size: 24, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: context.tt.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ),
          if (count != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    iconColor.withOpacity(0.2),
                    iconColor.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: iconColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Text(
                '$count',
                style: context.tt.labelMedium?.copyWith(
                  color: iconColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          if (action != null && onAction != null)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onAction,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        context.ci.brandSoft.withOpacity(0.6),
                        context.ci.brandSoft.withOpacity(0.4),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: context.ci.brand.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        action!,
                        style: context.tt.labelMedium?.copyWith(
                          color: context.ci.brand,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: context.ci.brand,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// KPI data model
class _KpiData {
  const _KpiData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.highlight = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool highlight;
}

/// Premium KPI grid with glassmorphism
class _PremiumKpiGrid extends StatelessWidget {
  const _PremiumKpiGrid({required this.items});
  final List<_KpiData> items;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(
              child: _PremiumKpiCard(data: items[i], index: i),
            ),
            if (i < items.length - 1) const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }
}

/// Premium KPI card with animations
class _PremiumKpiCard extends StatelessWidget {
  const _PremiumKpiCard({required this.data, required this.index});
  final _KpiData data;
  final int index;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 300 + (index * 50)),
        curve: Curves.easeOut,
        builder: (context, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          decoration: BoxDecoration(
            gradient: data.highlight
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      data.color.withOpacity(0.18),
                      data.color.withOpacity(0.08),
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      context.ci.surface,
                      context.ci.sunken.withOpacity(0.4),
                    ],
                  ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: data.highlight
                  ? data.color.withOpacity(0.4)
                  : context.ci.line.withOpacity(0.5),
              width: data.highlight ? 1.5 : 1,
            ),
            boxShadow: data.highlight
                ? [
                    BoxShadow(
                      color: data.color.withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: context.ci.sunken.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            children: [
              // Icon with gradient background
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      data.color.withOpacity(0.2),
                      data.color.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: data.color.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(data.icon, size: 26, color: data.color),
              ),
              const SizedBox(height: 14),
              Text(
                data.value,
                style: numStyle(
                  context,
                  size: 24,
                  color: data.color,
                  w: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                data.label,
                style: context.tt.labelSmall?.copyWith(
                  color: context.ci.muted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Premium empty state
class _PremiumEmptyState extends StatelessWidget {
  const _PremiumEmptyState({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? context.ci.success;
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              effectiveColor.withOpacity(0.15),
              effectiveColor.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: effectiveColor.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: effectiveColor.withOpacity(0.1),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    effectiveColor.withOpacity(0.25),
                    effectiveColor.withOpacity(0.15),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: effectiveColor.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, size: 36, color: effectiveColor),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                message,
                style: context.tt.bodyLarge?.copyWith(
                  color: context.ci.ink,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium approvals alert
class _PremiumApprovalsAlert extends StatelessWidget {
  const _PremiumApprovalsAlert({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.ci.warningSoft.withOpacity(0.8),
                  context.ci.warningSoft.withOpacity(0.4),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.ci.warning.withOpacity(0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.ci.warning.withOpacity(0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        context.ci.warning.withOpacity(0.3),
                        context.ci.warning.withOpacity(0.2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: context.ci.warning.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.approval_rounded,
                    size: 28,
                    color: context.ci.warning,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    '$count طلب إجازة مستني قرارك',
                    style: context.tt.titleSmall?.copyWith(
                      color: context.ci.warning,
                      fontWeight: FontWeight.w800,
                      height: 1.5,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: context.ci.warning,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium banner
class _PremiumBanner extends StatelessWidget {
  const _PremiumBanner({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.18),
              color.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.35), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withOpacity(0.2),
                    color.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                message,
                style: context.tt.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium activities card
class _PremiumActivitiesCard extends StatelessWidget {
  const _PremiumActivitiesCard({required this.activities});
  final List<Obj> activities;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              context.ci.surface,
              context.ci.sunken.withOpacity(0.4),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: context.ci.line.withOpacity(0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: context.ci.sunken.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            for (var i = 0; i < activities.length; i++) ...[
              Row(
                children: [
                  // Time container
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.ci.brandSoft.withOpacity(0.6),
                          context.ci.brandSoft.withOpacity(0.4),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: context.ci.brand.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      f.time(activities[i].t('schedule_from')),
                      style: mono(
                        context,
                        size: 13,
                        color: context.ci.brand,
                        w: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Timeline indicator
                  Container(
                    width: 4,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          context.ci.brand,
                          context.ci.brand.withOpacity(0.5),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: context.ci.brand.withOpacity(0.3),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activities[i].s('title'),
                          style: context.tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: context.ci.info.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: context.ci.info.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            lbl(activityType, activities[i].s('type')),
                            style: context.tt.labelSmall?.copyWith(
                              color: context.ci.info,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (i < activities.length - 1) const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }
}

/// Premium pipeline card
class _PremiumPipelineCard extends StatelessWidget {
  const _PremiumPipelineCard({
    required this.total,
    required this.stages,
    required this.maxValue,
    required this.onTap,
  });

  final double total;
  final List<Obj> stages;
  final double maxValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.ci.surface,
                  context.ci.sunken.withOpacity(0.4),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.ci.line.withOpacity(0.5),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.ci.sunken.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            context.ci.success.withOpacity(0.2),
                            context.ci.success.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: context.ci.success.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        size: 22,
                        color: context.ci.success,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.money(total),
                            style: numStyle(
                              context,
                              size: 24,
                              color: context.ci.success,
                              w: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'قيمة الفرص المفتوحة',
                            style: context.tt.labelSmall?.copyWith(
                              color: context.ci.muted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                for (var i = 0; i < stages.length; i++) ...[
                  Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(
                          stages[i].s('name'),
                          style: context.tt.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: context.ci.sunken,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: (stages[i].d('value') / maxValue)
                                .clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    context.ci.brand,
                                    context.ci.brand.withOpacity(0.7),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: context.ci.brand.withValues(
                                      alpha: 0.4,
                                    ),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              context.ci.brandSoft.withOpacity(0.6),
                              context.ci.brandSoft.withOpacity(0.4),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: context.ci.brand.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '${stages[i].i('count')}',
                          style: mono(
                            context,
                            size: 13,
                            color: context.ci.brand,
                            w: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (i < stages.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium card wrapper for existing widgets
class _PremiumCardWrapper extends StatelessWidget {
  const _PremiumCardWrapper({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: context.ci.sunken.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(20), child: child),
    );
  }
}

/* ================================================================== Task Tile */

class TaskTile extends StatelessWidget {
  const TaskTile(this.t, {super.key, this.showAssignee = false});
  final Obj t;
  final bool showAssignee;

  @override
  Widget build(BuildContext context) {
    final late = t.b('late');
    final due = t.t('due_date');
    final status = t.s('status');
    final isDone = status == 'done';

    // Build semantic label
    String semanticLabel = 'مهمة: ${t.s('title')}. ';
    semanticLabel += 'الحالة: ${lbl(taskStatus, status)}. ';
    if (late) {
      semanticLabel += 'متأخرة. ';
    }
    if (due != null) {
      semanticLabel += 'موعد التسليم: ${f.dateShort(due)}. ';
    }
    if (showAssignee && t.has('assignee')) {
      semanticLabel += 'المكلف: ${t.ref('assignee')}. ';
    }
    semanticLabel += 'اضغط لفتح التفاصيل';

    return RepaintBoundary(
      child: Semantics(
        label: semanticLabel,
        button: true,
        onTap: () => context.push('/tasks/${t.i('id')}'),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push('/tasks/${t.i('id')}'),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.ci.surface,
                    context.ci.sunken.withOpacity(0.3),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: late
                      ? context.ci.danger.withOpacity(0.45)
                      : context.ci.line.withOpacity(0.5),
                  width: late ? 1.5 : 1,
                ),
                boxShadow: [
                  if (late)
                    BoxShadow(
                      color: context.ci.danger.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  BoxShadow(
                    color: context.ci.sunken.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status indicator strip with glow
                  Container(
                    width: 5,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: late
                            ? [
                                context.ci.danger,
                                context.ci.danger.withOpacity(0.6),
                              ]
                            : [
                                toneColors(context, taskTone(status)).$1,
                                toneColors(
                                  context,
                                  taskTone(status),
                                ).$1.withOpacity(0.6),
                              ],
                      ),
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: [
                        BoxShadow(
                          color: late
                              ? context.ci.danger.withOpacity(0.4)
                              : toneColors(
                                  context,
                                  taskTone(status),
                                ).$1.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title with icon
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    late
                                        ? context.ci.danger.withValues(
                                            alpha: 0.15,
                                          )
                                        : toneColors(
                                            context,
                                            taskTone(status),
                                          ).$1.withOpacity(0.15),
                                    late
                                        ? context.ci.danger.withValues(
                                            alpha: 0.08,
                                          )
                                        : toneColors(
                                            context,
                                            taskTone(status),
                                          ).$1.withOpacity(0.08),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                isDone
                                    ? Icons.check_circle_rounded
                                    : (late
                                          ? Icons.warning_rounded
                                          : Icons
                                                .radio_button_unchecked_rounded),
                                size: 18,
                                color: late
                                    ? context.ci.danger
                                    : toneColors(context, taskTone(status)).$1,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                t.s('title'),
                                style: context.tt.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.4,
                                  letterSpacing: -0.1,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Pills and info
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _PremiumPill(
                              label: lbl(taskStatus, status),
                              tone: taskTone(status),
                            ),
                            if (t.s('priority') != 'normal' &&
                                t.s('priority').isNotEmpty)
                              _PremiumPill(
                                label: lbl(taskPriority, t.s('priority')),
                                tone: priorityTone(t.s('priority')),
                                icon: Icons.flag_rounded,
                              ),
                            if (showAssignee && t.has('assignee'))
                              _InfoChip(
                                icon: Icons.person_outline_rounded,
                                label: t.ref('assignee'),
                                color: context.ci.brand,
                              ),
                            if (t.has('project'))
                              _InfoChip(
                                icon: Icons.folder_outlined,
                                label: t.ref('project'),
                                color: context.ci.info,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Due date section
                  if (due != null && !isDone) ...[
                    const SizedBox(width: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: late
                              ? [
                                  context.ci.danger.withOpacity(0.15),
                                  context.ci.danger.withOpacity(0.08),
                                ]
                              : [
                                  context.ci.sunken,
                                  context.ci.sunken.withOpacity(0.5),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: late
                              ? context.ci.danger.withOpacity(0.35)
                              : context.ci.line.withOpacity(0.5),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                late
                                    ? Icons.schedule_rounded
                                    : Icons.event_outlined,
                                size: 15,
                                color: late
                                    ? context.ci.danger
                                    : context.ci.muted,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                f.dateShort(due),
                                style: mono(
                                  context,
                                  size: 12,
                                  color: late
                                      ? context.ci.danger
                                      : context.ci.ink,
                                  w: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            f.until(due),
                            style: mono(
                              context,
                              size: 10.5,
                              color: late
                                  ? context.ci.danger
                                  : context.ci.subtle,
                              w: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium pill with glassmorphism
class _PremiumPill extends StatelessWidget {
  const _PremiumPill({required this.label, required this.tone, this.icon});

  final String label;
  final Tone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = toneColors(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.$2, colors.$2.withOpacity(0.5)],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.$1.withOpacity(0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: colors.$1),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: context.tt.labelSmall?.copyWith(
              color: colors.$1,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Info chip for metadata
class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.15),
            color.withOpacity(0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: context.tt.labelSmall?.copyWith(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/* ================================================================== Ticket Tile */

class TicketTile extends StatelessWidget {
  const TicketTile(this.t, {super.key});
  final Obj t;

  @override
  Widget build(BuildContext context) {
    final sla = t.j['sla_minutes'];
    final slaMin = sla is num ? sla.toInt() : null;
    final priority = t.s('priority');
    final status = t.s('status');

    // Build semantic label
    String semanticLabel = 'تذكرة رقم ${t.s('number')}: ${t.s('subject')}. ';
    semanticLabel += 'الأولوية: ${lbl(ticketPriority, priority)}. ';
    semanticLabel += 'الحالة: ${lbl(ticketStatus, status)}. ';
    if (slaMin != null) {
      if (slaMin < 0) {
        semanticLabel += 'متأخرة ${slaMin.abs()} دقيقة. ';
      } else {
        semanticLabel += 'باقي $slaMin دقيقة. ';
      }
    }
    semanticLabel += 'اضغط لفتح التفاصيل';

    return RepaintBoundary(
      child: Semantics(
        label: semanticLabel,
        button: true,
        onTap: () => context.push('/tickets/${t.i('id')}'),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push('/tickets/${t.i('id')}'),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    context.ci.surface,
                    context.ci.sunken.withOpacity(0.3),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: context.ci.line.withOpacity(0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: context.ci.sunken.withOpacity(0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              context.ci.sunken,
                              context.ci.sunken.withOpacity(0.5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: context.ci.line.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          t.s('number'),
                          style: mono(context, size: 12, w: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Pill(
                        lbl(ticketPriority, priority),
                        tone: priorityTone(priority),
                        dense: true,
                      ),
                      const Spacer(),
                      if (slaMin != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: slaMin < 0
                                  ? [
                                      context.ci.dangerSoft,
                                      context.ci.dangerSoft.withValues(
                                        alpha: 0.7,
                                      ),
                                    ]
                                  : (slaMin < 60
                                        ? [
                                            context.ci.attnSoft,
                                            context.ci.attnSoft.withValues(
                                              alpha: 0.7,
                                            ),
                                          ]
                                        : [
                                            context.ci.sunken,
                                            context.ci.sunken.withValues(
                                              alpha: 0.7,
                                            ),
                                          ]),
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: slaMin < 0
                                  ? context.ci.danger.withOpacity(0.35)
                                  : (slaMin < 60
                                        ? context.ci.attn.withValues(
                                            alpha: 0.35,
                                          )
                                        : context.ci.line),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            f.left(slaMin),
                            style: mono(
                              context,
                              size: 11.5,
                              color: slaMin < 0
                                  ? context.ci.danger
                                  : (slaMin < 60
                                        ? context.ci.attn
                                        : context.ci.muted),
                              w: FontWeight.w700,
                            ),
                          ),
                        )
                      else
                        Pill(
                          lbl(ticketStatus, status),
                          tone: ticketTone(status),
                          dense: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Title
                  Text(
                    t.s('subject'),
                    style: context.tt.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Client
                  if (t.has('client')) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: context.ci.muted.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.business_rounded,
                            size: 14,
                            color: context.ci.muted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t.ref('client'),
                            style: context.tt.bodySmall?.copyWith(
                              color: context.ci.muted,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* ================================================================== Search */

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Obj? res;
  bool busy = false;
  String q = '';

  Future<void> run(String v) async {
    q = v.trim();
    if (q.length < 2) return setState(() => res = null);
    setState(() => busy = true);
    try {
      final r = await Api.I.get('search', {'q': q});
      if (mounted && v.trim() == q) setState(() => res = r.o('data'));
    } on ApiError catch (_) {
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  static const groups = {
    'leads': ('فرص البيع', 'chart', '/leads/'),
    'persons': ('العملاء', 'users', '/persons/'),
    'organizations': ('الشركات', 'folder', '/organizations/'),
    'projects': ('المشاريع', 'code', '/projects/'),
    'tickets': ('التذاكر', 'bug', '/tickets/'),
    'tasks': ('المهام', 'tasks', '/tasks/'),
    'employees': ('الموظفين', 'staff', '/hr/employees/'),
  };

  @override
  Widget build(BuildContext context) => CiPage(
    title: 'بحث',
    eyebrow: 'في كل الـ CRM',
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Premium Search Field
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.ci.sunken.withOpacity(0.5),
                context.ci.sunken.withOpacity(0.2),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.ci.sunken, width: 1),
            boxShadow: [
              BoxShadow(
                color: context.ci.ink.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: CommandField(
            hint: 'اسم عميل، مشروع، تذكرة، موظف...',
            autofocus: true,
            onChanged: run,
          ),
        ),
        if (busy)
          Padding(
            padding: const EdgeInsets.all(24),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 400),
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: const LinearProgressIndicator(minHeight: 3),
              ),
            ),
          ),
        if (res != null && groups.keys.every((k) => res!.l(k).isEmpty))
          _PremiumSearchEmpty(query: q),
        if (res != null)
          for (final g in groups.entries)
            if (res!.l(g.key).isNotEmpty) ...[
              _PremiumSearchSectionHeader(
                icon: g.value.$2,
                title: g.value.$1,
                count: res!.l(g.key).length,
              ),
              for (final x in res!.l(g.key))
                _PremiumSearchResultTile(
                  icon: g.value.$2,
                  title: x.s('name'),
                  subtitle: x.has('code') || x.has('number')
                      ? x.s('code', x.s('number'))
                      : null,
                  onTap: () => context.push('${g.value.$3}${x.i('id')}'),
                ),
              const SizedBox(height: 16),
            ],
      ],
    ),
  );
}

/* ================================================================== Notifications */

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final key = GlobalKey<PagedListState>();
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'الإشعارات',
    eyebrow: 'الجرس',
    actions: [
      Container(
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.ci.brandSoft,
              context.ci.brandSoft.withOpacity(0.6),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.ci.brand.withOpacity(0.15),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: context.ci.brand.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextButton(
          onPressed: () async {
            await Api.I.post('notifications/read-all');
            Session.I.setBadges(notices: 0);
            key.currentState?.refresh();
          },
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: Text(
            'قريت الكل',
            style: context.tt.labelMedium?.copyWith(
              color: context.ci.brand,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    ],
    body: PagedList(
      key: key,
      path: 'notifications',
      search: false,
      empty: 'مفيش إشعارات',
      emptyIcon: 'bell',
      separator: 10,
      item: (c, n) => _PremiumNotificationTile(notification: n),
    ),
  );
}

// Premium Search UI Components

class _PremiumNotificationTile extends StatelessWidget {
  final Obj notification;
  const _PremiumNotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final isRead = n.b('is_read');

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      builder: (context, value, child) => Transform.translate(
        offset: Offset(0, 10 * (1 - value)),
        child: Opacity(opacity: value, child: child),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isRead
                ? [
                    context.ci.sunken.withOpacity(0.5),
                    context.ci.sunken.withOpacity(0.2),
                  ]
                : [
                    context.ci.brandSoft.withValues(
                      alpha: context.ci.dark ? 0.35 : 0.4,
                    ),
                    context.ci.brandSoft.withValues(
                      alpha: context.ci.dark ? 0.2 : 0.25,
                    ),
                  ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRead
                ? context.ci.sunken
                : context.ci.brand.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isRead
                  ? context.ci.ink.withOpacity(0.03)
                  : context.ci.brand.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              if (!isRead) Api.I.post('notifications/${n.i('id')}/read');
              final link = n.s('link');
              final route = crmLinkRoute(link);
              if (route != null) context.push(route);
            },
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status indicator with glow effect
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(
                      gradient: isRead
                          ? null
                          : RadialGradient(
                              colors: [
                                context.ci.brand,
                                context.ci.brand.withOpacity(0.5),
                              ],
                            ),
                      color: isRead ? context.ci.line : null,
                      shape: BoxShape.circle,
                      boxShadow: isRead
                          ? null
                          : [
                              BoxShadow(
                                color: context.ci.brand.withOpacity(0.5),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.s('title'),
                          style: context.tt.titleSmall?.copyWith(
                            fontWeight: isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                            letterSpacing: -0.2,
                            color: isRead ? context.ci.ink : context.ci.brand,
                          ),
                        ),
                        if (n.has('body')) ...[
                          const SizedBox(height: 6),
                          Text(
                            n.s('body'),
                            style: context.tt.bodySmall?.copyWith(
                              color: context.ci.muted,
                              height: 1.5,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Time badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          context.ci.sunken.withOpacity(0.5),
                          context.ci.sunken.withOpacity(0.3),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.ci.sunken, width: 1),
                    ),
                    child: Text(
                      f.ago(n.t('created_at')),
                      style: mono(
                        context,
                        size: 11,
                        color: context.ci.subtle,
                        w: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Premium Search UI Components

class _PremiumSearchEmpty extends StatelessWidget {
  final String query;
  const _PremiumSearchEmpty({required this.query});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 32),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.ci.sunken.withOpacity(0.5),
            context.ci.sunken.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.ci.sunken, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  context.ci.muted.withOpacity(0.15),
                  context.ci.muted.withOpacity(0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: CiIcon('search', size: 56, color: context.ci.muted),
          ),
          const SizedBox(height: 20),
          Text(
            'مفيش نتايج',
            style: context.tt.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'مفيش حاجة بتطابق "$query"',
            style: context.tt.bodyMedium?.copyWith(color: context.ci.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PremiumSearchSectionHeader extends StatelessWidget {
  final String icon;
  final String title;
  final int count;

  const _PremiumSearchSectionHeader({
    required this.icon,
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 24, 0, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  context.ci.brandSoft,
                  context.ci.brandSoft.withOpacity(0.6),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.ci.brand.withOpacity(0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: context.ci.brand.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CiIcon(icon, size: 20, color: context.ci.brand),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: context.tt.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  context.ci.brandSoft.withOpacity(0.5),
                  context.ci.brandSoft.withOpacity(0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: context.ci.brand.withOpacity(0.15),
                width: 1,
              ),
            ),
            child: Text(
              '$count',
              style: context.tt.labelSmall?.copyWith(
                color: context.ci.brand,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumSearchResultTile extends StatelessWidget {
  final String icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _PremiumSearchResultTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.ci.sunken.withOpacity(0.5),
            context.ci.sunken.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.ci.sunken, width: 1),
        boxShadow: [
          BoxShadow(
            color: context.ci.ink.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        context.ci.sunken,
                        context.ci.sunken.withOpacity(0.6),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: context.ci.sunken, width: 1),
                  ),
                  child: CiIcon(icon, size: 20, color: context.ci.muted),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: context.tt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: mono(
                            context,
                            size: 11.5,
                            color: context.ci.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: context.ci.sunken.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 20,
                    color: context.ci.subtle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// CRM web links in the bell -> screens in the app.
String? crmLinkRoute(String link) {
  final m = <RegExp, String Function(Match)>{
    RegExp(r'team-tasks/(\d+)'): (m) => '/tasks/${m[1]}',
    RegExp(r'tickets/view/(\d+)'): (m) => '/tickets/${m[1]}',
    RegExp(r'projects/view/(\d+)'): (m) => '/projects/${m[1]}',
    RegExp(r'leads/view/(\d+)'): (m) => '/leads/${m[1]}',
    RegExp(r'invoices/view/(\d+)'): (m) => '/invoices/${m[1]}',
    RegExp(r'careers/view/(\d+)'): (m) => '/careers/${m[1]}',
    RegExp(r'employees/leaves'): (m) => '/hr/leaves',
    RegExp(r'employees/payslip/(\d+)'): (m) => '/hr/payslips/${m[1]}',
    RegExp(r'employees/(\d+)'): (m) => '/hr/employees/${m[1]}',
    RegExp(r'employees/me'): (m) => '/me',
    RegExp(r'/chat'): (m) => '/chat',
  };
  for (final e in m.entries) {
    final x = e.key.firstMatch(link);
    if (x != null) return e.value(x);
  }
  return null;
}
