import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/api_cache.dart';
import '../core/brand_system.dart';
import '../core/constants.dart';
import '../core/fmt.dart' as f;
import '../core/labels.dart';
import '../core/obj.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../ui/data.dart';
import '../ui/forms.dart';
import '../ui/kit.dart';
import '../ui/premium_states.dart';

final _personsKey = GlobalKey<PagedListState>(),
    _orgsKey = GlobalKey<PagedListState>(),
    _boardKey = GlobalKey<LoaderState>();

/// Krayin's default stage codes, in the CRM's Arabic wording.
const stageNames = {
  'new': 'جديد',
  'follow-up': 'متابعة',
  'prospect': 'محتمل',
  'negotiation': 'تفاوض',
  'won': 'اتكسب',
  'lost': 'اتخسر',
};
String stageName(Obj s) => stageNames[s.s('code')] ?? s.s('name');

Color stageColor(BuildContext c, String code) => switch (code) {
  'won' => c.ci.success,
  'lost' => c.ci.danger,
  'negotiation' => c.ci.attn,
  'prospect' => c.ci.info,
  _ => c.ci.brand,
};

/* ================================================================== leads board */

class LeadsBoardScreen extends StatefulWidget {
  const LeadsBoardScreen({super.key});
  @override
  State<LeadsBoardScreen> createState() => _LeadsBoardScreenState();
}

class _LeadsBoardScreenState extends State<LeadsBoardScreen> {
  int stage = -1;
  String q = '';

  void _refreshLeadsInBackground(String q, BuildContext context) {
    Future.delayed(Duration.zero, () async {
      try {
        final data = await Api.I.get('leads/board', {if (q.isNotEmpty) 'q': q});
        final cacheKey = q.isEmpty ? CacheKeys.leads() : 'leads_search_$q';
        await ApiCache.I.set(
          cacheKey,
          data.j,
          ttl: const Duration(minutes: 1),
        );
        
        // Update UI with fresh data
        if (context.mounted) {
          _boardKey.currentState?.updateData(data);
        }
      } catch (_) {
        // Silent fail - cached data already shown
      }
    });
  }

  @override
  Widget build(BuildContext context) => CiPage(
    title: 'الفرص',
    eyebrow: 'sales.pipeline',
    fab: !Session.I.can('lead_create')
        ? null
        : FloatingActionButton(
            onPressed: () => context
                .push('/leads/new')
                .then((_) => _boardKey.currentState?.reload()),
            child: const CiIcon('plus', size: 22),
          ),
    body: Loader(
      key: _boardKey,
      load: () async {
        // Aggressive cache for leads board (1 minute)
        // Different cache key for search vs full board
        final cacheKey = q.isEmpty ? CacheKeys.leads() : 'leads_search_$q';
        final cached = await ApiCache.I.get(cacheKey);
        
        if (cached != null) {
          // Return cached immediately, refresh in background
          _refreshLeadsInBackground(q, context);
          return Obj.of(cached);
        }

        final data = await Api.I.get('leads/board', {if (q.isNotEmpty) 'q': q});
        
        // Cache for 1 minute
        await ApiCache.I.set(
          cacheKey,
          data.j,
          ttl: const Duration(minutes: 1),
        );
        
        return data;
      },
      builder: (c, d, reload) {
        final stages = d.l('stages');
        if (stages.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text('لا توجد مراحل', style: c.tt.bodyLarge),
            ),
          );
        }
        
        final open = stages.where(
          (s) => s.s('code') != 'won' && s.s('code') != 'lost',
        );
        final pipeValue = open.fold<double>(0, (a, s) => a + s.d('value'));
        final won = stages.where((s) => s.s('code') == 'won').firstOrNull;
        final sel = stage < 0 || stage >= stages.length
            ? stages.indexWhere((s) => s.i('count') > 0).clamp(0, stages.length - 1)
            : stage;
        final cur = stages[sel.clamp(0, stages.length - 1)];

        return CustomScrollView(
          slivers: [
            // Premium KPI Cards
            SliverToBoxAdapter(
              child: _PremiumKpiRow(
                items: [
                  _KpiData(
                    label: 'في الطريق',
                    value: f.money(pipeValue, short: true),
                    icon: Icons.trending_up_rounded,
                    color: SectionColors.salesPrimary,
                  ),
                  _KpiData(
                    label: 'فرص مفتوحة',
                    value: '${open.fold<int>(0, (a, s) => a + s.i('count'))}',
                    icon: Icons.folder_open_rounded,
                    color: c.ci.brand,
                  ),
                  _KpiData(
                    label: 'اتكسبت',
                    value: f.money(won?.d('value') ?? 0, short: true),
                    icon: Icons.check_circle_rounded,
                    color: c.ci.success,
                  ),
                ],
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: Spacing.lg)),

            // Premium Pipeline Visualization
            SliverToBoxAdapter(
              child: _PremiumPipelineCard(
                stages: stages,
                currentStage: cur,
                onStageSelected: (index) => setState(() => stage = index),
              ),
            ),

            SliverToBoxAdapter(child: SizedBox(height: Spacing.md)),

            // Leads list
            SliverToBoxAdapter(
              child: _PremiumSectionHeader(
                title: stageName(cur),
                count: cur.i('count'),
                color: stageColor(c, cur.s('code')),
              ),
            ),

            cur.l('leads').isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: PremiumEmptyState(
                      icon: Icons.inbox_rounded,
                      title: 'مفيش فرص هنا',
                      subtitle: 'مفيش فرص في المرحلة دي حالياً',
                      illustrationColor: stageColor(c, cur.s('code')),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: EdgeInsets.only(bottom: Spacing.sm),
                        child: _PremiumLeadTile(cur.l('leads')[index]),
                      ),
                      childCount: cur.l('leads').length,
                    ),
                  ),
            
            SliverToBoxAdapter(child: SizedBox(height: Spacing.lg)),
          ],
        );
      },
    ),
  );
}

// ============================================================================
// Premium Components for Sales/Leads
// ============================================================================

class _KpiData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  _KpiData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class _PremiumKpiRow extends StatelessWidget {
  final List<_KpiData> items;
  const _PremiumKpiRow({required this.items});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Expanded(
            child: TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 300 + (i * 50)),
              tween: Tween(begin: 0, end: 1),
              curve: Curves.easeOut,
              builder: (context, value, child) => Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              ),
              child: _PremiumKpiCard(data: items[i]),
            ),
          ),
          if (i < items.length - 1) SizedBox(width: Spacing.sm),
        ],
      ],
    );
  }
}

class _PremiumKpiCard extends StatelessWidget {
  final _KpiData data;
  const _PremiumKpiCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        padding: EdgeInsets.all(Spacing.md),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              context.ci.surface,
              context.ci.sunken.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(BrandRadius.lg),
          border: Border.all(
            color: context.ci.line.withOpacity(0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: data.color.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(Spacing.xs),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    data.color.withOpacity(0.15),
                    data.color.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: data.color.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Icon(data.icon, size: 20, color: data.color),
            ),
            SizedBox(height: Spacing.sm),
            Text(
              data.value,
              style: TextStyle(
                fontFamily: kDisplay,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: context.ci.ink,
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: Spacing.micro),
            Text(
              data.label,
              style: context.tt.labelSmall?.copyWith(
                color: context.ci.muted,
                fontWeight: BrandTypography.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumPipelineCard extends StatelessWidget {
  final List<Obj> stages;
  final Obj? currentStage;
  final Function(int) onStageSelected;

  const _PremiumPipelineCard({
    required this.stages,
    required this.currentStage,
    required this.onStageSelected,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = stages.fold<double>(
      1,
      (a, s) => s.d('value') > a ? s.d('value') : a,
    );

    return Container(
      padding: EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.ci.surface,
            context.ci.sunken.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(BrandRadius.lg),
        border: Border.all(
          color: context.ci.line.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: BrandShadows.medium(context.ci.sunken),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(Spacing.xs),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      SectionColors.salesPrimary.withOpacity(0.15),
                      SectionColors.salesPrimary.withOpacity(0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: SectionColors.salesPrimary.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.ssid_chart_rounded,
                  size: 18,
                  color: SectionColors.salesPrimary,
                ),
              ),
              SizedBox(width: Spacing.sm),
              Text(
                'مراحل البيع',
                style: context.tt.titleMedium?.copyWith(
                  fontWeight: BrandTypography.bold,
                  letterSpacing: BrandTypography.spacingNormal,
                ),
              ),
            ],
          ),
          SizedBox(height: Spacing.md),
          for (var i = 0; i < stages.length; i++)
            _PremiumFunnelRow(
              stage: stages[i],
              maxValue: maxValue,
              isActive: stages[i] == currentStage,
              onTap: () => onStageSelected(i),
            ),
        ],
      ),
    );
  }
}

class _PremiumFunnelRow extends StatelessWidget {
  final Obj stage;
  final double maxValue;
  final bool isActive;
  final VoidCallback onTap;

  const _PremiumFunnelRow({
    required this.stage,
    required this.maxValue,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = stageColor(context, stage.s('code'));
    final progress = (stage.d('value') / maxValue).clamp(0.02, 1.0);

    return Padding(
      padding: EdgeInsets.only(bottom: Spacing.xs),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(BrandRadius.sm),
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: Spacing.xs,
              horizontal: Spacing.micro,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 70,
                  child: Text(
                    stageName(stage),
                    style: context.tt.labelMedium?.copyWith(
                      color: isActive ? context.ci.ink : context.ci.muted,
                      fontWeight: isActive
                          ? BrandTypography.semiBold
                          : BrandTypography.medium,
                    ),
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        height: 28,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              context.ci.sunken.withOpacity(0.5),
                              context.ci.sunken.withOpacity(0.3),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(BrandRadius.sm),
                          border: Border.all(
                            color: context.ci.line.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        duration: BrandAnimations.medium,
                        curve: Curves.easeOut,
                        tween: Tween(begin: 0, end: progress),
                        builder: (context, value, child) =>
                            FractionallySizedBox(
                              widthFactor: value,
                              child: Container(
                                height: 28,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isActive
                                        ? [color, color.withOpacity(0.8)]
                                        : [
                                            color.withOpacity(0.4),
                                            color.withOpacity(0.3),
                                          ],
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    BrandRadius.sm,
                                  ),
                                  boxShadow: isActive
                                      ? [
                                          BoxShadow(
                                            color: color.withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                            ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: Spacing.sm),
                Container(
                  width: 32,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: isActive
                      ? BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              color.withOpacity(0.2),
                              color.withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(BrandRadius.sm),
                          border: Border.all(
                            color: color.withOpacity(0.3),
                            width: 1,
                          ),
                        )
                      : null,
                  child: Text(
                    '${stage.i('count')}',
                    style: numStyle(
                      context,
                      size: 13,
                      color: isActive ? color : context.ci.muted,
                      w: isActive
                          ? BrandTypography.bold
                          : BrandTypography.medium,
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

class _PremiumSectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _PremiumSectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: Spacing.md, right: Spacing.micro),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Spacing.xs),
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
            child: Icon(Icons.folder_rounded, size: 18, color: color),
          ),
          SizedBox(width: Spacing.sm),
          Text(
            title,
            style: context.tt.titleMedium?.copyWith(
              fontWeight: BrandTypography.bold,
              letterSpacing: BrandTypography.spacingNormal,
            ),
          ),
          SizedBox(width: Spacing.xs),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Spacing.sm,
              vertical: Spacing.micro,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.2),
                  color.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(BrandRadius.sm),
              border: Border.all(color: color.withOpacity(0.3), width: 1),
            ),
            child: Text(
              '$count',
              style: context.tt.labelSmall?.copyWith(
                color: color,
                fontWeight: BrandTypography.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PremiumLeadTile extends StatelessWidget {
  final Obj lead;
  const _PremiumLeadTile(this.lead);

  @override
  Widget build(BuildContext context) {
    final rotten = lead.i('rotten_days') > 0;

    return RepaintBoundary(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: Spacing.micro),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              context.ci.surface,
              context.ci.sunken.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(BrandRadius.lg),
          border: Border.all(
            color: rotten
                ? context.ci.attn.withOpacity(0.3)
                : context.ci.line.withOpacity(0.5),
            width: rotten ? 1.5 : 1,
          ),
          boxShadow: [
            if (rotten)
              BoxShadow(
                color: context.ci.attn.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            BoxShadow(
              color: context.ci.sunken.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push('/leads/${lead.i('id')}'),
            borderRadius: BorderRadius.circular(BrandRadius.lg),
            child: Padding(
              padding: EdgeInsets.all(Spacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lead.s('title'),
                          style: context.tt.titleSmall?.copyWith(
                            fontWeight: BrandTypography.semiBold,
                            letterSpacing: -0.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: Spacing.xs),
                        Row(
                          children: [
                            if (lead.has('organization')) ...[
                              Icon(
                                Icons.business_rounded,
                                size: 14,
                                color: context.ci.muted,
                              ),
                              SizedBox(width: Spacing.micro),
                              Flexible(
                                child: Text(
                                  lead.ref('organization'),
                                  style: context.tt.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                            if (lead.has('person')) ...[
                              if (lead.has('organization'))
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: Spacing.xs,
                                  ),
                                  child: Text('·', style: context.tt.bodySmall),
                                ),
                              Icon(
                                Icons.person_rounded,
                                size: 14,
                                color: context.ci.muted,
                              ),
                              SizedBox(width: Spacing.micro),
                              Flexible(
                                child: Text(
                                  lead.ref('person'),
                                  style: context.tt.bodySmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (rotten) ...[
                          SizedBox(height: Spacing.xs),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Spacing.sm,
                              vertical: Spacing.micro,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  context.ci.attnSoft.withOpacity(0.5),
                                  context.ci.attnSoft.withOpacity(0.3),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(
                                BrandRadius.sm,
                              ),
                              border: Border.all(
                                color: context.ci.attn.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 12,
                                  color: context.ci.attn,
                                ),
                                SizedBox(width: Spacing.micro),
                                Text(
                                  'واقفة من ${lead.i('rotten_days')} يوم',
                                  style: context.tt.labelSmall?.copyWith(
                                    color: context.ci.attn,
                                    fontWeight: BrandTypography.semiBold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: Spacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Spacing.sm,
                          vertical: Spacing.xs,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              SectionColors.salesPrimary.withValues(
                                alpha: 0.15,
                              ),
                              SectionColors.salesPrimary.withValues(
                                alpha: 0.08,
                              ),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(BrandRadius.sm),
                          border: Border.all(
                            color: SectionColors.salesPrimary.withValues(
                              alpha: 0.2,
                            ),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          f.money(lead.d('value'), short: true),
                          style: numStyle(
                            context,
                            size: 15,
                            color: SectionColors.salesPrimary,
                            w: BrandTypography.bold,
                          ),
                        ),
                      ),
                      if (lead.has('expected_close_date')) ...[
                        SizedBox(height: Spacing.xs),
                        Row(
                          children: [
                            Icon(
                              Icons.event_rounded,
                              size: 12,
                              color: context.ci.muted,
                            ),
                            SizedBox(width: Spacing.micro),
                            Text(
                              f.dateShort(lead.t('expected_close_date')),
                              style: mono(
                                context,
                                size: 11,
                                color: context.ci.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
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

class LeadScreen extends StatelessWidget {
  const LeadScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'فرصة',
    eyebrow: 'lead #$id',
    body: Loader(
      load: () => Api.I.get('leads/$id'),
      builder: (c, r, reload) {
        final l = r.o('data');
        final stages = l.o('pipeline').l('stages');
        final open = stages
            .where((s) => s.s('code') != 'won' && s.s('code') != 'lost')
            .toList();
        final idx = open.indexWhere((s) => s.i('id') == l.refId('stage'));
        final code = l.o('stage').s('code');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Pill(
                  stageNames[code] ?? l.ref('stage'),
                  tone: code == 'won'
                      ? Tone.success
                      : (code == 'lost' ? Tone.danger : Tone.brand),
                ),
                const Spacer(),
                if (l.has('source'))
                  Text(l.s('source'), style: mono(c, size: 11)),
              ],
            ),
            const SizedBox(height: 10),
            Text(l.s('title'), style: c.tt.headlineSmall),
            const SizedBox(height: 6),
            Text(
              f.money(l.d('value')),
              style: numStyle(c, size: 26, color: c.ci.brand),
            ),
            const SizedBox(height: 18),
            if (code != 'won' && code != 'lost') ...[
              StageTrack(total: open.length, done: idx + 1),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final s in open)
                    Expanded(
                      child: Text(
                        stageName(s),
                        textAlign: TextAlign.center,
                        style: c.tt.labelSmall!.copyWith(
                          fontSize: 10,
                          color: s.i('id') == l.refId('stage')
                              ? c.ci.brand
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        final v = await pickOne(c, 'انقلها لمرحلة', {
                          for (final s in stages) '${s.i('id')}': stageName(s),
                        }, current: '${l.refId('stage')}');
                        if (v == null || !c.mounted) return;
                        final target = stages.firstWhere(
                          (s) => '${s.i('id')}' == v,
                        );
                        String? reason;
                        if (target.s('code') == 'lost') {
                          reason = await askText(
                            c,
                            'ليه اتخسرت؟',
                            hint: 'السبب',
                            action: 'سجّل',
                          );
                          if (reason == null) return;
                        }
                        if (!c.mounted) return;
                        if (await doAction(
                              c,
                              () => Api.I.post('leads/$id/stage', {
                                'stage_id': int.parse(v),
                                'lost_reason': ?reason,
                              }),
                            ) !=
                            null)
                          reload();
                      },
                      child: const Text('غيّر المرحلة'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => c
                        .push(
                          '/activities/new?lead=$id${l.refId('person') > 0 ? '&person=${l.refId('person')}' : ''}',
                        )
                        .then((_) => reload()),
                    child: const Text('نشاط'),
                  ),
                ],
              ),
            ],
            if (code == 'lost' && l.has('lost_reason'))
              Panel(
                color: c.ci.dangerSoft,
                child: Text(
                  'سبب الخسارة: ${l.s('lost_reason')}',
                  style: c.tt.bodyMedium,
                ),
              ),
            const SizedBox(height: 12),
            if (l.has('phone') || l.has('email'))
              _ContactActions(phone: l.sn('phone'), email: l.sn('email')),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  if (l.has('person'))
                    KV(
                      'العميل',
                      l.ref('person'),
                      onTap: () => c.push('/persons/${l.refId('person')}'),
                    ),
                  if (l.has('organization'))
                    KV(
                      'الشركة',
                      l.ref('organization'),
                      onTap: () =>
                          c.push('/organizations/${l.refId('organization')}'),
                    ),
                  KV('المسؤول', l.ref('owner', '—')),
                  if (l.has('type')) KV('النوع', l.s('type')),
                  KV(
                    'الإغلاق المتوقع',
                    f.dateShort(l.t('expected_close_date')),
                    monoValue: true,
                  ),
                  KV('اتفتحت', f.dateShort(l.t('created_at')), monoValue: true),
                ],
              ),
            ),
            if (l.s('description').isNotEmpty) ...[
              const SectionTitle('التفاصيل'),
              Panel(
                child: Text(
                  l.s('description'),
                  style: c.tt.bodyMedium!.copyWith(height: 1.7),
                ),
              ),
            ],
            if (l.l('products').isNotEmpty) ...[
              const SectionTitle('المنتجات'),
              Panel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Column(
                  children: [
                    for (final p in l.l('products'))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(p.s('name'), style: c.tt.bodyMedium),
                            ),
                            Text(
                              '${p.s('quantity')} × ${f.group(p.d('price'))}',
                              style: mono(c, size: 11.5),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (l.l('quotes').isNotEmpty) ...[
              const SectionTitle('عروض الأسعار'),
              for (final q in l.l('quotes'))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(
                    onTap: () => c.push('/quotes/${q.i('id')}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(q.s('subject'), style: c.tt.titleSmall),
                        ),
                        Text(
                          f.money(q.d('grand_total')),
                          style: numStyle(c, size: 14),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
            SectionTitle('الأنشطة', count: l.l('activities').length),
            ActivityList(l.l('activities'), onChanged: reload),
          ],
        );
      },
    ),
  );
}

class _ContactActions extends StatelessWidget {
  const _ContactActions({this.phone, this.email});
  final String? phone, email;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        if (phone != null) ...[
          Expanded(
            child: _Act(
              icon: Icons.call_rounded,
              label: 'اتصل',
              onTap: () => call(phone!),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Act(
              icon: Icons.chat_rounded,
              label: 'واتساب',
              onTap: () => whatsapp(phone!),
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (email != null)
          Expanded(
            child: _Act(
              icon: Icons.alternate_email_rounded,
              label: 'إيميل',
              onTap: () => context.push(
                '/mail/compose?to=${Uri.encodeComponent(email!)}',
              ),
            ),
          ),
      ],
    ),
  );
}

class _Act extends StatelessWidget {
  const _Act({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(
      children: [
        Icon(icon, size: 20, color: context.ci.brand),
        const SizedBox(height: 4),
        Text(label, style: context.tt.labelMedium),
      ],
    ),
  );
}

/* ================================================================== people */

class PersonsScreen extends StatelessWidget {
  const PersonsScreen({super.key});
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'العملاء',
    eyebrow: 'contacts.persons',
    fab: !Session.I.can('person_create')
        ? null
        : FloatingActionButton(
            onPressed: () => context
                .push('/persons/new')
                .then((_) => _personsKey.currentState?.refresh()),
            child: const CiIcon('plus', size: 22),
          ),
    body: PagedList(
      key: _personsKey,
      path: 'persons',
      searchHint: 'اسم، تليفون أو إيميل',
      empty: 'مفيش عملاء',
      emptyIcon: 'users',
      separator: 8,
      item: (c, p) => Panel(
        onTap: () => c.push('/persons/${p.i('id')}'),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            Avatar(p.s('name'), size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.s('name'), style: c.tt.titleSmall),
                  Text(
                    [
                      if (p.has('job_title')) p.s('job_title'),
                      if (p.has('organization')) p.ref('organization'),
                    ].join(' · '),
                    style: c.tt.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (p.ls('phones').isNotEmpty)
              IconButton(
                onPressed: () => call(p.ls('phones').first),
                icon: Icon(Icons.call_rounded, size: 20, color: c.ci.brand),
              ),
          ],
        ),
      ),
    ),
  );
}

class PersonScreen extends StatelessWidget {
  const PersonScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'عميل',
    eyebrow: 'person #$id',
    actions: [
      if (Session.I.can('lead_create'))
        IconButton(
          tooltip: 'فرصة جديدة',
          onPressed: () => context.push('/leads/new?person=$id'),
          icon: const CiIcon('plus', size: 20),
        ),
    ],
    body: Loader(
      load: () => Api.I.get('persons/$id'),
      builder: (c, r, reload) {
        final p = r.o('data');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Avatar(p.s('name'), size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.s('name'), style: c.tt.headlineSmall),
                      Text(
                        [
                          if (p.has('job_title')) p.s('job_title'),
                          if (p.has('organization')) p.ref('organization'),
                        ].join(' · '),
                        style: c.tt.bodyMedium!.copyWith(color: c.ci.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ContactActions(
              phone: p.ls('phones').firstOrNull,
              email: p.ls('emails').firstOrNull,
            ),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (final x in p.ls('phones'))
                    KV('تليفون', x, monoValue: true, onTap: () => call(x)),
                  for (final x in p.ls('emails'))
                    KV(
                      'إيميل',
                      x,
                      monoValue: true,
                      onTap: () =>
                          c.push('/mail/compose?to=${Uri.encodeComponent(x)}'),
                    ),
                  if (p.has('organization'))
                    KV(
                      'الشركة',
                      p.ref('organization'),
                      onTap: () =>
                          c.push('/organizations/${p.refId('organization')}'),
                    ),
                ],
              ),
            ),
            SectionTitle('الفرص', count: p.l('leads').length),
            for (final l in p.l('leads'))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Panel(
                  onTap: () => c.push('/leads/${l.i('id')}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.s('title'), style: c.tt.titleSmall),
                            Text(l.s('stage'), style: c.tt.bodySmall),
                          ],
                        ),
                      ),
                      Text(
                        f.money(l.d('value'), short: true),
                        style: numStyle(c, size: 14),
                      ),
                    ],
                  ),
                ),
              ),
            SectionTitle(
              'الأنشطة',
              action: 'نشاط جديد',
              onAction: () =>
                  c.push('/activities/new?person=$id').then((_) => reload()),
            ),
            ActivityList(p.l('activities'), onChanged: reload),
          ],
        );
      },
    ),
  );
}

class OrganizationsScreen extends StatelessWidget {
  const OrganizationsScreen({super.key});
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'الشركات',
    eyebrow: 'contacts.organizations',
    fab: !Session.I.can('organization_create')
        ? null
        : FloatingActionButton(
            onPressed: () => context
                .push('/organizations/new')
                .then((_) => _orgsKey.currentState?.refresh()),
            child: const CiIcon('plus', size: 22),
          ),
    body: PagedList(
      key: _orgsKey,
      path: 'organizations',
      searchHint: 'اسم الشركة',
      empty: 'مفيش شركات',
      emptyIcon: 'database',
      separator: 8,
      item: (c, o) => Panel(
        onTap: () => c.push('/organizations/${o.i('id')}'),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            Avatar(o.s('name'), size: 40, group: true),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(o.s('name'), style: c.tt.titleSmall),
                  if (o.s('address').isNotEmpty)
                    Text(o.s('address'), style: c.tt.bodySmall),
                ],
              ),
            ),
            Text(
              '${o.i('persons_count')}',
              style: numStyle(c, size: 14, color: c.ci.muted),
            ),
            const SizedBox(width: 4),
            CiIcon('users', size: 16, color: c.ci.subtle),
          ],
        ),
      ),
    ),
  );
}

class OrganizationScreen extends StatelessWidget {
  const OrganizationScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'شركة',
    eyebrow: 'organization #$id',
    actions: [
      if ([
        'person_create',
        'ticket_create',
        'project_create',
        'invoice_create',
      ].any(Session.I.can))
        PopupMenuButton<String>(
          icon: const CiIcon('plus', size: 20),
          onSelected: (v) => context.push(v),
          itemBuilder: (c) => [
            if (Session.I.can('person_create'))
              PopupMenuItem(
                value: '/persons/new?organization=$id',
                child: const Text('جهة اتصال جديدة'),
              ),
            if (Session.I.can('ticket_create'))
              PopupMenuItem(
                value: '/tickets/new?organization=$id',
                child: const Text('تذكرة جديدة'),
              ),
            if (Session.I.can('project_create'))
              PopupMenuItem(
                value: '/projects/new?organization=$id',
                child: const Text('مشروع جديد'),
              ),
            if (Session.I.can('invoice_create'))
              PopupMenuItem(
                value: '/invoices/new?organization=$id',
                child: const Text('فاتورة جديدة'),
              ),
          ],
        ),
    ],
    body: Loader(
      load: () => Api.I.get('organizations/$id'),
      builder: (c, r, reload) {
        final o = r.o('data');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Avatar(o.s('name'), size: 56, group: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.s('name'), style: c.tt.headlineSmall),
                      if (o.s('address').isNotEmpty)
                        Text(
                          o.s('address'),
                          style: c.tt.bodyMedium!.copyWith(color: c.ci.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            SectionTitle('الأشخاص', count: o.l('persons').length),
            for (final p in o.l('persons'))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Panel(
                  onTap: () => c.push('/persons/${p.i('id')}'),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Row(
                    children: [
                      Avatar(p.s('name'), size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.s('name'), style: c.tt.titleSmall),
                            if (p.has('job_title'))
                              Text(p.s('job_title'), style: c.tt.bodySmall),
                          ],
                        ),
                      ),
                      if (p.ls('phones').isNotEmpty)
                        IconButton(
                          onPressed: () => call(p.ls('phones').first),
                          icon: Icon(
                            Icons.call_rounded,
                            size: 20,
                            color: c.ci.brand,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (o.l('projects').isNotEmpty) ...[
              SectionTitle('المشاريع', count: o.l('projects').length),
              for (final p in o.l('projects'))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(
                    onTap: () => c.push('/projects/${p.i('id')}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Text(
                          p.s('code'),
                          style: mono(
                            c,
                            size: 11.5,
                            color: c.ci.brand,
                            w: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(p.s('name'), style: c.tt.titleSmall),
                        ),
                        Pill(
                          lbl(projectStage, p.s('stage')),
                          dense: true,
                          tone: Tone.brand,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}

/* ================================================================== activities */

class ActivityList extends StatelessWidget {
  const ActivityList(this.items, {super.key, this.onChanged});
  final List<Obj> items;
  final Future<void> Function()? onChanged;
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty)
      return Text('لسه مفيش أنشطة.', style: context.tt.bodySmall);
    return Column(
      children: [
        for (final a in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ActivityTile(a, onChanged: onChanged),
          ),
      ],
    );
  }
}

class ActivityTile extends StatelessWidget {
  const ActivityTile(this.a, {super.key, this.onChanged});
  final Obj a;
  final Future<void> Function()? onChanged;
  static const _icons = {
    'call': Icons.call_rounded,
    'meeting': Icons.groups_rounded,
    'lunch': Icons.restaurant_rounded,
    'note': Icons.sticky_note_2_rounded,
    'task': Icons.task_alt_rounded,
    'email': Icons.mail_rounded,
    'file': Icons.attach_file_rounded,
    'system': Icons.bolt_rounded,
  };
  @override
  Widget build(BuildContext context) {
    final done = a.b('is_done');
    final schedulable = [
      'call',
      'meeting',
      'lunch',
      'task',
    ].contains(a.s('type'));
    final from = a.t('schedule_from');
    return Panel(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: done ? context.ci.sunken : context.ci.brandSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _icons[a.s('type')] ?? Icons.circle,
              size: 17,
              color: done ? context.ci.subtle : context.ci.brand,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.s('title', lbl(activityType, a.s('type'))),
                  style: context.tt.titleSmall!.copyWith(
                    decoration: done && schedulable
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (a.s('comment').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      a.s('comment'),
                      style: context.tt.bodySmall,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  children: [
                    Text(
                      from != null
                          ? f.dateTime(from)
                          : f.ago(a.t('created_at')),
                      style: mono(context, size: 10.5),
                    ),
                    if (a.has('lead'))
                      GestureDetector(
                        onTap: () => context.push('/leads/${a.refId('lead')}'),
                        child: Text(
                          a.ref('lead'),
                          style: context.tt.labelSmall!.copyWith(
                            color: context.ci.brand,
                          ),
                        ),
                      ),
                    if (a.has('user'))
                      Text(a.ref('user'), style: context.tt.labelSmall),
                  ],
                ),
              ],
            ),
          ),
          if (schedulable && onChanged != null)
            IconButton(
              tooltip: done ? 'رجّعها' : 'خلصت',
              onPressed: () async {
                if (await doAction(
                      context,
                      () => Api.I.put('activities/${a.i('id')}', {
                        'is_done': done ? 0 : 1,
                      }),
                      success: done
                          ? 'رجعت مفتوحة.'
                          : 'تمام، اتعلّمت إنها خلصت.',
                    ) !=
                    null)
                  onChanged!();
              },
              icon: Icon(
                done
                    ? Icons.check_box_rounded
                    : Icons.check_box_outline_blank_rounded,
                color: done ? context.ci.brand : context.ci.control,
              ),
            ),
        ],
      ),
    );
  }
}

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});
  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final _key = GlobalKey<LoaderState>();
  bool showDone = false;
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'الأجندة',
    eyebrow: 'activities',
    actions: [
      TextButton(
        onPressed: () => setState(() => showDone = !showDone),
        child: Text(showDone ? 'اخفي اللي خلص' : 'اعرض اللي خلص'),
      ),
    ],
    fab: FloatingActionButton(
      onPressed: () => context
          .push('/activities/new')
          .then((_) => _key.currentState?.reload()),
      child: const CiIcon('plus', size: 22),
    ),
    body: Loader(
      key: _key,
      load: () => Api.I.get('activities'),
      builder: (c, r, reload) {
        final all = r
            .l('data')
            .where((a) => showDone || !a.b('is_done'))
            .toList();
        if (all.isEmpty)
          return const EmptyState(
            'الأجندة فاضية',
            body: 'مفيش مكالمات أو اجتماعات في الأسبوعين الجايين.',
            icon: 'calendar',
          );
        final byDay = <String, List<Obj>>{};
        for (final a in all) {
          byDay
              .putIfAbsent(
                f.ymd(a.t('schedule_from') ?? DateTime.now()),
                () => [],
              )
              .add(a);
        }
        final today = f.ymd(DateTime.now());
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final e in byDay.entries) ...[
              SectionTitle(
                e.key == today ? 'النهارده' : f.dateLong(DateTime.parse(e.key)),
                count: e.value.length,
              ),
              ActivityList(e.value, onChanged: reload),
            ],
          ],
        );
      },
    ),
  );
}

class NewActivityScreen extends StatefulWidget {
  const NewActivityScreen({super.key, this.leadId, this.personId});
  final int? leadId, personId;
  @override
  State<NewActivityScreen> createState() => _NewActivityScreenState();
}

class _NewActivityScreenState extends State<NewActivityScreen> {
  String type = 'call';
  final title = TextEditingController(),
      comment = TextEditingController(),
      location = TextEditingController();
  DateTime day = DateTime.now();
  TimeOfDay from = TimeOfDay.fromDateTime(
    DateTime.now().add(const Duration(hours: 1)),
  ).replacing(minute: 0);
  int minutes = 30;
  bool busy = false;

  @override
  Widget build(BuildContext context) {
    final note = type == 'note';
    return CiPage(
      title: 'نشاط جديد',
      eyebrow: 'activities.new',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          FieldLabel(
            'النوع',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in ['call', 'meeting', 'lunch', 'task', 'note'])
                  CiChip(
                    selected: type == k,
                    label: lbl(activityType, k),
                    onSelected: (_) => setState(() => type = k),
                  ),
              ],
            ),
          ),
          if (!note)
            FieldLabel(
              'العنوان',
              child: TextField(
                controller: title,
                decoration: InputDecoration(
                  hintText: type == 'call'
                      ? 'مكالمة متابعة مع...'
                      : 'اجتماع عن...',
                ),
              ),
            ),
          if (!note) ...[
            Row(
              children: [
                Expanded(
                  child: FieldLabel(
                    'اليوم',
                    child: PickBox(
                      text: f.dateShort(day),
                      onTap: () async {
                        final d = await pickDate(context, initial: day);
                        if (d != null) setState(() => day = d);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FieldLabel(
                    'الساعة',
                    child: PickBox(
                      icon: 'clock',
                      text: '${f.two(from.hour)}:${f.two(from.minute)}',
                      onTap: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: from,
                        );
                        if (t != null) setState(() => from = t);
                      },
                    ),
                  ),
                ),
              ],
            ),
            FieldLabel(
              'المدة',
              child: Wrap(
                spacing: 8,
                children: [
                  for (final m in [15, 30, 60, 90, 120])
                    CiChip(
                      selected: minutes == m,
                      label: m < 60
                          ? '$m دقيقة'
                          : '${m / 60 == (m ~/ 60) ? m ~/ 60 : m / 60} ساعة',
                      onSelected: (_) => setState(() => minutes = m),
                    ),
                ],
              ),
            ),
            if (type == 'meeting' || type == 'lunch')
              FieldLabel('المكان', child: TextField(controller: location)),
          ],
          FieldLabel(
            note ? 'الملاحظة' : 'ملاحظات',
            child: TextField(controller: comment, minLines: 3, maxLines: 8),
          ),
          FilledButton(
            onPressed: busy ? null : _save,
            child: const Text('احفظ'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (type != 'note' && title.text.trim().isEmpty)
      return toast(context, 'اكتب عنوان النشاط.', error: true);
    if (type == 'note' && comment.text.trim().isEmpty)
      return toast(context, 'اكتب الملاحظة.', error: true);
    setState(() => busy = true);
    final start = DateTime(
      day.year,
      day.month,
      day.day,
      from.hour,
      from.minute,
    );
    String ts(DateTime d) =>
        '${f.ymd(d)} ${f.two(d.hour)}:${f.two(d.minute)}:00';
    final r = await doAction(
      context,
      () => Api.I.post('activities', {
        'type': type,
        'title': title.text.trim(),
        'comment': comment.text.trim(),
        if (type != 'note') 'schedule_from': ts(start),
        if (type != 'note')
          'schedule_to': ts(start.add(Duration(minutes: minutes))),
        'location': location.text.trim(),
        'lead_id': widget.leadId,
        'person_id': widget.personId,
      }),
    );
    if (!mounted) return;
    setState(() => busy = false);
    if (r != null) context.pop(true);
  }
}

/* ================================================================== quotes + products */

class QuotesScreen extends StatelessWidget {
  const QuotesScreen({super.key});
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'عروض الأسعار',
    eyebrow: 'sales.quotes',
    body: PagedList(
      path: 'quotes',
      searchHint: 'موضوع العرض',
      empty: 'مفيش عروض أسعار',
      emptyIcon: 'invoice',
      item: (c, q) {
        final expired = q.t('expired_at')?.isBefore(DateTime.now()) ?? false;
        return Panel(
          onTap: () => c.push('/quotes/${q.i('id')}'),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(q.s('subject'), style: c.tt.titleSmall),
                    const SizedBox(height: 3),
                    Text(
                      [
                        if (q.has('person')) q.ref('person'),
                        if (q.has('lead')) q.ref('lead'),
                      ].join(' · '),
                      style: c.tt.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    f.money(q.d('grand_total')),
                    style: numStyle(c, size: 15),
                  ),
                  if (q.has('expired_at'))
                    Text(
                      expired
                          ? 'انتهى'
                          : 'لحد ${f.dateShort(q.t('expired_at'))}',
                      style: mono(
                        c,
                        size: 10.5,
                        color: expired ? c.ci.danger : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}

class QuoteScreen extends StatelessWidget {
  const QuoteScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'عرض سعر',
    eyebrow: 'quote #$id',
    body: Loader(
      load: () => Api.I.get('quotes/$id'),
      builder: (c, r, reload) {
        final q = r.o('data');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(q.s('subject'), style: c.tt.headlineSmall),
            const SizedBox(height: 6),
            Text(
              f.money(q.d('grand_total')),
              style: numStyle(c, size: 28, color: c.ci.brand),
            ),
            const SizedBox(height: 14),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  if (q.has('person'))
                    KV(
                      'العميل',
                      q.ref('person'),
                      onTap: () => c.push('/persons/${q.refId('person')}'),
                    ),
                  if (q.has('lead'))
                    KV(
                      'الفرصة',
                      q.ref('lead'),
                      onTap: () => c.push('/leads/${q.refId('lead')}'),
                    ),
                  KV('المسؤول', q.ref('owner', '—')),
                  KV(
                    'صالح لحد',
                    f.dateShort(q.t('expired_at')),
                    monoValue: true,
                  ),
                ],
              ),
            ),
            const SectionTitle('البنود'),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  for (final it in q.l('items'))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it.s('name'), style: c.tt.bodyMedium),
                                if (it.has('sku'))
                                  Text(it.s('sku'), style: mono(c, size: 10.5)),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                f.group(it.d('total')),
                                style: numStyle(c, size: 13),
                              ),
                              Text(
                                '${it.s('quantity')} × ${f.group(it.d('price'))}',
                                style: mono(c, size: 10.5),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  Divider(color: c.ci.line),
                  KV('المجموع', f.money(q.d('sub_total')), monoValue: true),
                  if (q.d('discount') > 0)
                    KV('خصم', '- ${f.money(q.d('discount'))}', monoValue: true),
                  if (q.d('tax') > 0)
                    KV('ضريبة', f.money(q.d('tax')), monoValue: true),
                  KV('الإجمالي', f.money(q.d('grand_total')), monoValue: true),
                ],
              ),
            ),
            if (q.s('description').isNotEmpty) ...[
              const SectionTitle('ملاحظات'),
              Panel(child: Text(q.s('description'), style: c.tt.bodyMedium)),
            ],
          ],
        );
      },
    ),
  );
}

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'المنتجات والخدمات',
    eyebrow: 'products',
    body: PagedList(
      path: 'products',
      searchHint: 'اسم أو كود',
      empty: 'مفيش منتجات',
      emptyIcon: 'database',
      separator: 8,
      item: (c, p) => Panel(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.s('name'), style: c.tt.titleSmall),
                  if (p.has('sku'))
                    Text(p.s('sku'), style: mono(c, size: 10.5)),
                  if (p.s('description').isNotEmpty)
                    Text(
                      p.s('description'),
                      style: c.tt.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Text(f.money(p.d('price')), style: numStyle(c, size: 14)),
          ],
        ),
      ),
    ),
  );
}
