import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/fmt.dart' as f;
import '../core/labels.dart';
import '../core/obj.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../core/constants.dart';
import '../core/brand_system.dart';
import '../ui/data.dart';
import '../ui/forms.dart';
import '../ui/kit.dart';

/// Get initials from name (first 2 letters)
String _initials(String name) {
  if (name.isEmpty) return '؟';
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty) return '؟';
  final first = parts[0];
  if (first.length >= 2) {
    return first.substring(0, 2).toUpperCase();
  }
  return first.toUpperCase();
}

Color attColor(BuildContext c, String s) => switch (s) {
  'present' => c.ci.success,
  'late' => c.ci.attn,
  'absent' => c.ci.danger,
  'excused' => c.ci.info,
  'remote' => c.ci.teal,
  'leave' => c.ci.info,
  'holiday' || 'off' => c.ci.control,
  _ => Colors.transparent,
};

String _ym(DateTime d) => '${d.year}-${f.two(d.month)}';
DateTime _parseYm(String ym) => DateTime.tryParse('$ym-01') ?? DateTime.now();

/* ================================================================== punch */

/// Premium Check in / check out card with glassmorphism design
class PunchCard extends StatefulWidget {
  const PunchCard({super.key, required this.today, this.onDone});
  final Obj today;
  final Future<void> Function()? onDone;
  @override
  State<PunchCard> createState() => _PunchCardState();
}

class _PunchCardState extends State<PunchCard>
    with SingleTickerProviderStateMixin {
  bool busy = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: BrandAnimations.durationMedium,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: BrandAnimations.curveSmooth),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.today;
    final inAt = t.t('check_in'), outAt = t.t('check_out');
    final done = inAt != null && outAt != null;
    final canCheckIn = inAt == null;
    final canCheckOut = inAt != null && outAt == null;
    final label = canCheckIn
        ? 'سجّل حضور'
        : (canCheckOut ? 'سجّل انصراف' : 'يومك خلص');
    final worked = inAt == null
        ? null
        : (outAt ?? DateTime.now()).difference(inAt);
    final lateMinutes = t.i('late_minutes');

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        decoration: BoxDecoration(
          color: context.ci.surface,
          borderRadius: BorderRadius.circular(BrandRadius.xl),
          border: Border.all(
            color: done
                ? context.ci.success.withValues(alpha: 0.3)
                : context.ci.line,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: context.ci.ink.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
              spreadRadius: -2,
            ),
          ],
        ),
        margin: EdgeInsets.symmetric(horizontal: BrandSpacing.md),
        padding: EdgeInsets.all(BrandSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: done
                        ? context.ci.success.withValues(alpha: 0.1)
                        : SectionColors.hr.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(BrandRadius.md),
                  ),
                  child: Icon(
                    done
                        ? Icons.check_circle_rounded
                        : Icons.access_time_rounded,
                    size: 20,
                    color: done ? context.ci.success : SectionColors.hr,
                  ),
                ),
                SizedBox(width: BrandSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        done ? 'تم تسجيل الحضور والانصراف' : 'الحضور اليوم',
                        style: context.tt.titleMedium?.copyWith(
                          fontWeight: FontWeights.bold,
                          color: context.ci.ink,
                        ),
                      ),
                      if (inAt == null && t.has('work_start'))
                        Text(
                          'الدوام يبدأ ${t.s('work_start')}',
                          style: context.tt.bodySmall?.copyWith(
                            color: context.ci.muted,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: BrandSpacing.lg),

            // Time Cards
            Row(
              children: [
                Expanded(
                  child: _TimeStampCard(
                    label: 'وقت الحضور',
                    time: inAt,
                    icon: Icons.login_rounded,
                    isWarning: lateMinutes > 0,
                    warningText: lateMinutes > 0
                        ? 'متأخر $lateMinutes د'
                        : null,
                  ),
                ),
                SizedBox(width: BrandSpacing.md),
                Expanded(
                  child: _TimeStampCard(
                    label: 'وقت الانصراف',
                    time: outAt,
                    icon: Icons.logout_rounded,
                  ),
                ),
              ],
            ),

            // Work Duration
            if (worked != null) ...[
              SizedBox(height: BrandSpacing.md),
              Container(
                padding: EdgeInsets.all(BrandSpacing.sm),
                decoration: BoxDecoration(
                  color: context.ci.sunken,
                  borderRadius: BorderRadius.circular(BrandRadius.md),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 16,
                      color: context.ci.muted,
                    ),
                    SizedBox(width: BrandSpacing.xs),
                    Text(
                      'إجمالي ساعات العمل: ',
                      style: context.tt.bodySmall?.copyWith(
                        color: context.ci.muted,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${worked.inHours} ساعة ${worked.inMinutes % 60} دقيقة',
                      style: context.tt.bodyMedium?.copyWith(
                        fontWeight: FontWeights.bold,
                        color: context.ci.ink,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Action Button
            if (!done) ...[
              SizedBox(height: BrandSpacing.lg),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: canCheckOut
                      ? context.ci.ink
                      : SectionColors.hr,
                  foregroundColor: canCheckOut ? context.ci.bg : SectionColors.on,
                  elevation: 2,
                  shadowColor: (canCheckOut ? context.ci.ink : SectionColors.hr)
                      .withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(BrandRadius.lg),
                  ),
                ),
                onPressed: busy
                    ? null
                    : () async {
                        final ok = await confirm(
                          context,
                          canCheckIn
                              ? 'هل تريد تسجيل الحضور الآن؟'
                              : 'هل تريد تسجيل الانصراف الآن؟',
                          yes: label,
                        );
                        if (!ok || !context.mounted) return;
                        setState(() => busy = true);
                        final r = await doAction(
                          context,
                          () => Api.I.post('hr/punch'),
                        );
                        if (r != null) HapticFeedback.mediumImpact();
                        if (mounted) setState(() => busy = false);
                        if (r != null) await widget.onDone?.call();
                      },
                child: busy
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            canCheckIn
                                ? Icons.login_rounded
                                : Icons.logout_rounded,
                            size: 20,
                          ),
                          SizedBox(width: BrandSpacing.sm),
                          Text(
                            label,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Time stamp display card
class _TimeStampCard extends StatelessWidget {
  const _TimeStampCard({
    required this.label,
    required this.time,
    required this.icon,
    this.isWarning = false,
    this.warningText,
  });

  final String label;
  final DateTime? time;
  final IconData icon;
  final bool isWarning;
  final String? warningText;

  @override
  Widget build(BuildContext context) {
    final hasTime = time != null;

    return Container(
      padding: EdgeInsets.all(BrandSpacing.md),
      decoration: BoxDecoration(
        color: hasTime
            ? (isWarning
                  ? context.ci.attn.withValues(alpha: 0.08)
                  : SectionColors.hr.withValues(alpha: 0.06))
            : context.ci.sunken,
        borderRadius: BorderRadius.circular(BrandRadius.lg),
        border: Border.all(
          color: hasTime
              ? (isWarning
                    ? context.ci.attn.withValues(alpha: 0.3)
                    : SectionColors.hr.withValues(alpha: 0.2))
              : context.ci.line,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 24,
            color: hasTime
                ? (isWarning ? context.ci.attn : SectionColors.hr)
                : context.ci.muted,
          ),
          SizedBox(height: BrandSpacing.sm),
          Text(
            label,
            style: context.tt.labelSmall?.copyWith(
              color: context.ci.muted,
              fontSize: 11,
              fontWeight: FontWeights.medium,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: BrandSpacing.xs),
          Text(
            hasTime ? f.time(time!) : '--:--',
            style: numStyle(
              context,
              size: 22,
              color: hasTime
                  ? (isWarning ? context.ci.attn : context.ci.ink)
                  : context.ci.subtle,
              w: FontWeights.bold,
            ),
            textDirection: TextDirection.ltr,
          ),
          if (warningText != null) ...[
            SizedBox(height: BrandSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.ci.attn.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(BrandRadius.sm),
              ),
              child: Text(
                warningText!,
                style: context.tt.labelSmall?.copyWith(
                  color: context.ci.attn,
                  fontWeight: FontWeights.bold,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/* ================================================================== my file + employee */

class MyFileScreen extends StatefulWidget {
  const MyFileScreen({super.key});
  @override
  State<MyFileScreen> createState() => _MyFileScreenState();
}

class _MyFileScreenState extends State<MyFileScreen> {
  String month = _ym(DateTime.now());
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'ملفي',
    eyebrow: 'hr.me',
    back: false,
    actions: [
      IconButton(
        onPressed: () => context.push('/settings'),
        icon: const CiIcon('gear', size: 20),
      ),
    ],
    body: Loader(
      key: ValueKey(month),
      load: () => Api.I.get('hr/me', {'month': month}),
      cache: true, // تفعيل الـ cache
      cacheKey: 'hr_me_$month',
      skeletonRows: 2, // تقليل rows
      builder: (c, d, reload) => d.b('no_file')
          ? Column(
              children: [
                const EmptyState('إنت لسه مالكش ملف موظف', icon: 'staff'),
                Text(
                  'اعمل لنفسك ملف لو عايز تسجّل حضورك وتشوف إجازاتك.',
                  style: c.tt.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    if (await doAction(c, () => Api.I.post('hr/me', {})) !=
                        null) {
                      reload();
                    }
                  },
                  child: const Text('اعمل ملفي'),
                ),
              ],
            )
          : EmployeeFile(
              d,
              onMonth: (m) => setState(() => month = m),
              reload: reload,
            ),
    ),
  );
}

class EmployeeScreen extends StatefulWidget {
  const EmployeeScreen({super.key, required this.id});
  final int id;
  @override
  State<EmployeeScreen> createState() => _EmployeeScreenState();
}

class _EmployeeScreenState extends State<EmployeeScreen> {
  String month = _ym(DateTime.now());
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'ملف موظف',
    eyebrow: 'hr.employee #${widget.id}',
    body: Loader(
      key: ValueKey(month),
      load: () => Api.I.get('hr/employees/${widget.id}', {'month': month}),
      builder: (c, d, reload) => EmployeeFile(
        d,
        onMonth: (m) => setState(() => month = m),
        reload: reload,
      ),
    ),
  );
}

/// Shared body of "ملفي" and an employee's file: header, today, month calendar, leave balance, payslips.
class EmployeeFile extends StatelessWidget {
  const EmployeeFile(
    this.d, {
    super.key,
    required this.onMonth,
    required this.reload,
  });
  final Obj d;
  final ValueChanged<String> onMonth;
  final Future<void> Function() reload;

  @override
  Widget build(BuildContext context) {
    final e = d.o('employee');
    final self = d.b('self');
    final sum = d.o('summary').o('sum');
    final bal = d.o('balance');
    final m = _parseYm(d.s('month'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Professional ID Card
        Container(
          decoration: BoxDecoration(
            color: context.ci.surface,
            borderRadius: BorderRadius.circular(BrandRadius.xl),
            border: Border.all(color: context.ci.line, width: 1),
            boxShadow: [
              BoxShadow(
                color: context.ci.ink.withValues(alpha: 0.04),
                blurRadius: 24,
                offset: const Offset(0, 8),
                spreadRadius: -4,
              ),
            ],
          ),
          margin: EdgeInsets.symmetric(horizontal: BrandSpacing.md),
          padding: EdgeInsets.all(BrandSpacing.xl),
          child: Column(
            children: [
              Row(
                children: [
                  // Circular Avatar with gradient border
                  Stack(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              SectionColors.hr,
                              SectionColors.hr.withValues(alpha: 0.6),
                            ],
                          ),
                        ),
                        padding: const EdgeInsets.all(2.5),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.ci.surface,
                          ),
                          padding: const EdgeInsets.all(2),
                          child: ClipOval(
                            child: Container(
                              width: 64,
                              height: 64,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: SectionColors.hr.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                _initials(e.s('name')),
                                style: context.tt.titleLarge?.copyWith(
                                  color: SectionColors.hr,
                                  fontWeight: FontWeights.bold,
                                  fontSize: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (self)
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: context.ci.success,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: context.ci.surface,
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: context.ci.success.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 4,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(width: BrandSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          e.s('name'),
                          style: context.tt.headlineSmall?.copyWith(
                            fontWeight: FontWeights.bold,
                            color: context.ci.ink,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: BrandSpacing.xs),
                        if (d.has('job_title'))
                          Text(
                            d.s('job_title'),
                            style: context.tt.bodyMedium?.copyWith(
                              color: context.ci.muted,
                              fontWeight: FontWeights.medium,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: BrandSpacing.lg),
              // Info Row
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: BrandSpacing.md,
                  vertical: BrandSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: context.ci.sunken,
                  borderRadius: BorderRadius.circular(BrandRadius.lg),
                ),
                child: Row(
                  children: [
                    // Employee Code
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: SectionColors.hr.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.badge_outlined,
                              size: 16,
                              color: SectionColors.hr,
                            ),
                          ),
                          SizedBox(width: BrandSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'الرقم الوظيفي',
                                  style: context.tt.labelSmall?.copyWith(
                                    color: context.ci.muted,
                                    fontSize: 10,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  e.s('code'),
                                  style: mono(
                                    context,
                                    size: 13,
                                    color: context.ci.ink,
                                    w: FontWeights.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: context.ci.line,
                      margin: EdgeInsets.symmetric(horizontal: BrandSpacing.sm),
                    ),
                    // Department
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: SectionColors.hr.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.business_outlined,
                              size: 16,
                              color: SectionColors.hr,
                            ),
                          ),
                          SizedBox(width: BrandSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'القسم',
                                  style: context.tt.labelSmall?.copyWith(
                                    color: context.ci.muted,
                                    fontSize: 10,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  d.o('department').s('name'),
                                  style: context.tt.bodySmall?.copyWith(
                                    color: context.ci.ink,
                                    fontWeight: FontWeights.semiBold,
                                    fontSize: 13,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
            ],
          ),
        ),
        SizedBox(height: BrandSpacing.lg),
        if (self)
          PunchCard(
            today: d.o('today').j.isEmpty
                ? const Obj({})
                : Obj({...d.o('today').j, 'work_start': d.s('work_start')}),
            onDone: reload,
          ),
        if (!self && (e.has('phone') || e.has('email')))
          Padding(
            padding: EdgeInsets.only(bottom: BrandSpacing.md),
            child: Row(
              children: [
                if (e.has('phone'))
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => call(e.s('phone')),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: SectionColors.hr.withValues(alpha: 0.3),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(
                        Icons.call_rounded,
                        size: 18,
                        color: SectionColors.hr,
                      ),
                      label: Text(
                        'اتصل',
                        style: TextStyle(color: SectionColors.hr),
                      ),
                    ),
                  ),
                if (e.has('phone') && e.has('email'))
                  SizedBox(width: BrandSpacing.sm),
                if (e.has('email'))
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => email(e.s('email')),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: SectionColors.hr.withValues(alpha: 0.3),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(
                        Icons.alternate_email_rounded,
                        size: 18,
                        color: SectionColors.hr,
                      ),
                      label: Text(
                        'إيميل',
                        style: TextStyle(color: SectionColors.hr),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        // Premium Month Navigator
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [
                context.ci.line.withValues(alpha: 0.05),
                context.ci.line.withValues(alpha: 0.1),
                context.ci.line.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(BrandRadius.md),
          ),
          padding: EdgeInsets.symmetric(vertical: BrandSpacing.xs),
          child: Row(
            children: [
              IconButton(
                tooltip: 'الشهر اللي فات',
                onPressed: () => onMonth(_ym(DateTime(m.year, m.month - 1))),
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: context.ci.control,
                    borderRadius: BorderRadius.circular(BrandRadius.sm),
                  ),
                  child: Icon(Icons.chevron_left_rounded, size: 20),
                ),
              ),
              Expanded(
                child: Text(
                  d.s('month_label'),
                  textAlign: TextAlign.center,
                  style: context.tt.titleMedium?.copyWith(
                    fontWeight: FontWeights.bold,
                    color: context.ci.ink,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'الشهر الجاي',
                onPressed: () => onMonth(_ym(DateTime(m.year, m.month + 1))),
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: context.ci.control,
                    borderRadius: BorderRadius.circular(BrandRadius.sm),
                  ),
                  child: Icon(Icons.chevron_right_rounded, size: 20),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: BrandSpacing.md),
        KpiStrip([
          ('حضور', '${sum.i('present')}', context.ci.success),
          (
            'تأخير',
            '${sum.i('late')}',
            sum.i('late') > 0 ? context.ci.attn : null,
          ),
          (
            'غياب',
            '${sum.i('absent')}',
            sum.i('absent') > 0 ? context.ci.danger : null,
          ),
          ('إجازة', '${sum.i('leave')}', SectionColors.hr),
        ]),
        SizedBox(height: BrandSpacing.md),
        MonthCalendar(d.l('calendar')),
        SizedBox(height: BrandSpacing.md),
        _Legend(),
        SizedBox(height: BrandSpacing.lg),
        SectionTitle(
          'رصيد الإجازات',
          action: self ? 'اطلب إجازة' : null,
          onAction: () => context.push('/hr/leaves/new').then((_) => reload()),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                SectionColors.hr.withValues(alpha: 0.1),
                SectionColors.hr.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(BrandRadius.lg),
            border: Border.all(color: SectionColors.hr.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: SectionColors.hr.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.all(BrandSpacing.lg),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          SectionColors.hr.withValues(alpha: 0.2),
                          SectionColors.hr.withValues(alpha: 0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(BrandRadius.md),
                    ),
                    child: Icon(
                      Icons.beach_access_rounded,
                      color: SectionColors.hr,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: BrandSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${bal.i('left')}',
                          style: numStyle(
                            context,
                            size: 36,
                            color: SectionColors.hr,
                            w: FontWeights.extraBold,
                          ),
                        ),
                        Text(
                          'يوم فاضلين من ${bal.i('allow')}',
                          style: context.tt.bodyMedium?.copyWith(
                            fontWeight: FontWeights.medium,
                            color: context.ci.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: BrandSpacing.lg),
              // Premium Progress Bar
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: context.ci.control,
                  borderRadius: BorderRadius.circular(BrandRadius.md),
                  boxShadow: [
                    BoxShadow(
                      color: context.ci.line.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(BrandRadius.md),
                  child: LinearProgressIndicator(
                    value: bal.i('allow') == 0
                        ? 0
                        : (bal.i('taken') / bal.i('allow'))
                              .clamp(0, 1)
                              .toDouble(),
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation(SectionColors.hr),
                  ),
                ),
              ),
              SizedBox(height: BrandSpacing.sm),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: context.ci.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(BrandRadius.xs),
                      border: Border.all(
                        color: context.ci.success.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      'خدت ${bal.i('taken')}',
                      style: context.tt.labelSmall?.copyWith(
                        color: context.ci.success,
                        fontWeight: FontWeights.semiBold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (bal.i('pending') > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: context.ci.warning.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(BrandRadius.xs),
                        border: Border.all(
                          color: context.ci.warning.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.hourglass_empty_rounded,
                            size: 12,
                            color: context.ci.warning,
                          ),
                          SizedBox(width: 4),
                          Text(
                            '${bal.i('pending')} مستنية موافقة',
                            style: context.tt.labelSmall?.copyWith(
                              color: context.ci.warning,
                              fontWeight: FontWeights.semiBold,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (d.l('leaves').isNotEmpty) ...[
          SectionTitle('طلبات الإجازة', count: d.l('leaves').length),
          for (final l in d.l('leaves'))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LeaveTile(l, onChanged: reload, mine: self),
            ),
        ],
        if (d.l('tasks').isNotEmpty) ...[
          SectionTitle('مهام مفتوحة', count: d.l('tasks').length),
          for (final t in d.l('tasks'))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                onTap: () => context.push('/tasks/${t.i('id')}'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(t.s('title'), style: context.tt.titleSmall),
                    ),
                    Pill(
                      lbl(taskStatus, t.s('status')),
                      tone: taskTone(t.s('status')),
                      dense: true,
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (d.l('payslips').isNotEmpty) ...[
          const SectionTitle('المرتبات'),
          for (final p in d.l('payslips'))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                onTap: () => context.push('/hr/payslips/${p.i('id')}'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.s('month_label', f.monthLabel(p.s('month'))),
                        style: context.tt.titleSmall,
                      ),
                    ),
                    Text(
                      f.money(p.d('net')),
                      style: numStyle(context, size: 15),
                    ),
                    const SizedBox(width: 10),
                    Pill(
                      lbl(slipStatus, p.s('status')),
                      tone: p.s('status') == 'paid'
                          ? Tone.success
                          : (p.s('status') == 'approved'
                                ? Tone.info
                                : Tone.muted),
                      dense: true,
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (!self || e.has('hire_date')) ...[
          const SectionTitle('البيانات'),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                KV(
                  'تاريخ التعيين',
                  f.dateShort(e.t('hire_date')),
                  monoValue: true,
                ),
                KV('نوع العقد', e.s('contract_label', '—')),
                if (d.o('department').has('manager'))
                  KV('المدير', d.o('department').s('manager')),
                if (e.has('phone')) KV('تليفون', e.s('phone'), monoValue: true),
                if (e.has('email')) KV('إيميل', e.s('email'), monoValue: true),
                KV(
                  'مواعيد الشغل',
                  '${d.s('work_start')} - ${d.s('work_end')}',
                  monoValue: true,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(BrandSpacing.md),
    decoration: BoxDecoration(
      color: context.ci.control.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(BrandRadius.md),
      border: Border.all(color: context.ci.line.withValues(alpha: 0.5)),
    ),
    child: Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        for (final k in [
          'present',
          'late',
          'absent',
          'leave',
          'remote',
          'holiday',
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: attColor(context, k),
                  borderRadius: BorderRadius.circular(BrandRadius.xs),
                  boxShadow: [
                    BoxShadow(
                      color: attColor(context, k).withValues(alpha: 0.3),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
              SizedBox(width: BrandSpacing.xs),
              Text(
                lbl(attStatus, k),
                style: context.tt.labelSmall?.copyWith(
                  fontWeight: FontWeights.medium,
                ),
              ),
            ],
          ),
      ],
    ),
  );
}

/// Premium Month Calendar with enhanced visual design
class MonthCalendar extends StatelessWidget {
  const MonthCalendar(this.days, {super.key, this.onTap});
  final List<Obj> days;
  final void Function(Obj day)? onTap;
  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    final lead = (days.first.i('dow') + 1) % 7; // Sat = 0
    final today = f.ymd(DateTime.now());
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [context.ci.bg, context.ci.control.withValues(alpha: 0.3)],
        ),
        borderRadius: BorderRadius.circular(BrandRadius.lg),
        border: Border.all(color: context.ci.line.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: context.ci.line.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(BrandSpacing.md),
      child: Column(
        children: [
          // Day names header
          Container(
            padding: EdgeInsets.symmetric(vertical: BrandSpacing.xs),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  context.ci.line.withValues(alpha: 0.05),
                  context.ci.line.withValues(alpha: 0.1),
                  context.ci.line.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(BrandRadius.sm),
            ),
            child: Row(
              children: [
                for (final n in [
                  'سبت',
                  'حد',
                  'اتنين',
                  'تلات',
                  'أربع',
                  'خميس',
                  'جمعة',
                ])
                  Expanded(
                    child: Text(
                      n,
                      textAlign: TextAlign.center,
                      style: context.tt.labelSmall!.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeights.bold,
                        letterSpacing: LetterSpacing.normal,
                        color: context.ci.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: BrandSpacing.sm),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: .9,
            children: [
              for (var i = 0; i < lead; i++) const SizedBox.shrink(),
              for (final d in days)
                _DayCell(
                  d,
                  isToday: d.s('date') == today,
                  onTap: onTap == null ? null : () => onTap!(d),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell(this.d, {required this.isToday, this.onTap});
  final Obj d;
  final bool isToday;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final s = d.s('status');
    final col = attColor(context, s);
    final day = DateTime.tryParse(d.s('date'))?.day ?? 0;
    final faded = s == 'future' || s == 'before';

    return InkWell(
      onTap: onTap ?? (faded ? null : () => _show(context)),
      borderRadius: BorderRadius.circular(BrandRadius.md),
      child: Container(
        decoration: BoxDecoration(
          gradient: col == Colors.transparent
              ? null
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    col.withValues(alpha: 0.15),
                    col.withValues(alpha: 0.08),
                  ],
                ),
          color: col == Colors.transparent
              ? context.ci.control.withValues(alpha: 0.3)
              : null,
          borderRadius: BorderRadius.circular(BrandRadius.md),
          border: Border.all(
            color: isToday
                ? SectionColors.hr
                : (col == Colors.transparent
                      ? context.ci.line.withValues(alpha: 0.3)
                      : col.withValues(alpha: 0.3)),
            width: isToday ? 2 : 1,
          ),
          boxShadow: isToday
              ? [
                  BoxShadow(
                    color: SectionColors.hr.withValues(alpha: 0.2),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$day',
              style: numStyle(
                context,
                size: 13,
                color: faded
                    ? context.ci.subtle
                    : (isToday ? SectionColors.hr : context.ci.ink),
                w: isToday ? FontWeights.bold : FontWeights.medium,
              ),
            ),
            SizedBox(height: BrandSpacing.micro),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: col,
                shape: BoxShape.circle,
                boxShadow: col == Colors.transparent
                    ? null
                    : [
                        BoxShadow(
                          color: col.withValues(alpha: 0.5),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _show(BuildContext context) {
    final lines = [
      lbl(attStatus, d.s('status')),
      if (d.has('in')) 'حضور ${f.time(d.t('in'))}',
      if (d.has('out')) 'انصراف ${f.time(d.t('out'))}',
      if (d.i('late') > 0) 'تأخير ${d.i('late')} د',
      if (d.has('holiday')) d.s('holiday'),
      if (d.has('note')) d.s('note'),
    ];
    toast(
      context,
      '${f.dateShort(DateTime.tryParse(d.s('date')))}: ${lines.join(' · ')}',
    );
  }
}

/* ================================================================== leaves */

class LeaveTile extends StatelessWidget {
  const LeaveTile(
    this.l, {
    super.key,
    this.onChanged,
    this.mine = true,
    this.decide = false,
  });
  final Obj l;
  final Future<void> Function()? onChanged;
  final bool mine, decide;
  @override
  Widget build(BuildContext context) {
    final from = DateTime.tryParse(l.s('from')),
        to = DateTime.tryParse(l.s('to'));
    final range = from == to || to == null
        ? f.dateShort(from)
        : '${f.dateShort(from)} ← ${f.dateShort(to)}';
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (l.has('employee')) ...[
                Avatar(l.ref('employee'), size: 30),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.has('employee')
                          ? l.ref('employee')
                          : 'إجازة ${l.s('type_label', lbl(leaveType, l.s('type')))}',
                      style: context.tt.titleSmall,
                    ),
                    Text(
                      '${l.has('employee') ? '${l.s('type_label')} · ' : ''}$range · ${l.i('days')} يوم',
                      style: context.tt.bodySmall,
                    ),
                  ],
                ),
              ),
              Pill(
                l.s('status_label', lbl(leaveStatus, l.s('status'))),
                tone: leaveTone(l.s('status')),
                dense: true,
              ),
            ],
          ),
          if (l.s('reason').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.s('reason'), style: context.tt.bodyMedium),
            ),
          if (l.has('manager_note'))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'رد المدير: ${l.s('manager_note')}',
                style: context.tt.bodySmall!.copyWith(color: context.ci.info),
              ),
            ),
          if (decide && l.s('status') == 'pending') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => _decide(context, 'approved'),
                    child: const Text('وافق'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _decide(context, 'rejected'),
                    child: const Text('ارفض'),
                  ),
                ),
              ],
            ),
          ],
          if (mine && !decide && l.s('status') == 'pending')
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () async {
                  if (!await confirm(
                        context,
                        'تلغي طلب الإجازة؟',
                        yes: 'ألغيه',
                        danger: true,
                      ) ||
                      !context.mounted) {
                    return;
                  }
                  if (await doAction(
                        context,
                        () => Api.I.post('hr/leaves/${l.i('id')}/cancel'),
                      ) !=
                      null) {
                    onChanged?.call();
                  }
                },
                child: Text(
                  'ألغي الطلب',
                  style: TextStyle(color: context.ci.danger),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _decide(BuildContext c, String decision) async {
    final note = await askText(
      c,
      decision == 'approved' ? 'موافقة على الإجازة' : 'رفض الإجازة',
      hint: 'ملاحظة للموظف (اختياري)',
      required: decision == 'rejected',
      action: decision == 'approved' ? 'وافق' : 'ارفض',
    );
    if (note == null || !c.mounted) return;
    if (await doAction(
          c,
          () => Api.I.post('hr/leaves/${l.i('id')}/decide', {
            'decision': decision,
            'note': note,
          }),
        ) !=
        null) {
      onChanged?.call();
    }
  }
}

class LeavesScreen extends StatelessWidget {
  const LeavesScreen({super.key});
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'الإجازات',
    eyebrow: 'hr.leaves',
    fab: FloatingActionButton.extended(
      onPressed: () => context.push('/hr/leaves/new'),
      icon: const CiIcon('plus', size: 18),
      label: const Text('اطلب إجازة'),
    ),
    body: Loader(
      load: () => Api.I.get('hr/leaves'),
      builder: (c, d, reload) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (d.b('deciding')) ...[
            SectionTitle('مستنية قرارك', count: d.l('inbox').length),
            if (d.l('inbox').isEmpty)
              Text('مفيش طلبات مستنية.', style: c.tt.bodySmall),
            for (final l in d.l('inbox'))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: LeaveTile(
                  l,
                  decide: true,
                  mine: false,
                  onChanged: reload,
                ),
              ),
          ],
          SectionTitle('طلباتي', count: d.l('mine').length),
          if (d.l('mine').isEmpty) Text('مفيش طلبات.', style: c.tt.bodySmall),
          for (final l in d.l('mine'))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LeaveTile(l, onChanged: reload),
            ),
          if (d.l('history').isNotEmpty) ...[
            const SectionTitle('اللي اتقرر'),
            for (final l in d.l('history'))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: LeaveTile(
                  l,
                  mine: false,
                  decide: true,
                  onChanged: reload,
                ),
              ),
          ],
        ],
      ),
    ),
  );
}

class NewLeaveScreen extends StatefulWidget {
  const NewLeaveScreen({super.key});
  @override
  State<NewLeaveScreen> createState() => _NewLeaveScreenState();
}

class _NewLeaveScreenState extends State<NewLeaveScreen> {
  String type = 'annual';
  DateTime from = DateTime.now().add(const Duration(days: 1));
  DateTime to = DateTime.now().add(const Duration(days: 1));
  final reason = TextEditingController();
  bool busy = false;

  @override
  Widget build(BuildContext context) => CiPage(
    title: 'طلب إجازة',
    eyebrow: 'hr.leaves.new',
    body: Loader(
      load: () => Api.I.get('hr/leaves'),
      builder: (c, d, reload) {
        final bal = d.o('balance');
        final types = d.o('types').j.isEmpty
            ? leaveType
            : d.o('types').j.map((k, v) => MapEntry(k, '$v'));
        final days = to.difference(from).inDays + 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              color: c.ci.brandSoft,
              border: c.ci.brand.withValues(alpha: .25),
              child: Row(
                children: [
                  Text(
                    '${bal.i('left')}',
                    style: numStyle(c, size: 26, color: c.ci.brand),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'يوم فاضلين في رصيد الاعتيادي',
                      style: c.tt.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FieldLabel(
              'نوع الإجازة',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in types.entries)
                    CiChip(
                      selected: type == e.key,
                      label: e.value,
                      onSelected: (_) => setState(() => type = e.key),
                    ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: FieldLabel(
                    'من',
                    child: PickBox(
                      text: f.dateShort(from),
                      onTap: () async {
                        final x = await pickDate(c, initial: from);
                        if (x != null) {
                          setState(() {
                            from = x;
                            if (to.isBefore(x)) to = x;
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FieldLabel(
                    'لحد',
                    child: PickBox(
                      text: f.dateShort(to),
                      onTap: () async {
                        final x = await pickDate(c, initial: to, first: from);
                        if (x != null) setState(() => to = x);
                      },
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '$days يوم (الجمعة والإجازات الرسمية مش بتتحسب)',
              style: c.tt.bodySmall,
            ),
            const SizedBox(height: 16),
            FieldLabel(
              'السبب',
              child: TextField(controller: reason, minLines: 2, maxLines: 5),
            ),
            FilledButton(
              onPressed: busy ? null : _save,
              child: const Text('ابعت الطلب'),
            ),
          ],
        );
      },
    ),
  );

  Future<void> _save() async {
    setState(() => busy = true);
    final r = await doAction(
      context,
      () => Api.I.post('hr/leaves', {
        'type': type,
        'start_date': f.ymd(from),
        'end_date': f.ymd(to),
        'reason': reason.text.trim(),
      }),
      success: 'الطلب اتبعت لمديرك.',
    );
    if (!mounted) return;
    setState(() => busy = false);
    if (r != null) context.pop(true);
  }
}

/* ================================================================== employees + attendance */

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});
  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  String q = '';
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'الموظفين',
    eyebrow: 'hr.employees',
    actions: [
      if (Session.I.can('hr_attendance'))
        IconButton(
          tooltip: 'الحضور',
          onPressed: () => context.push('/hr/attendance'),
          icon: const CiIcon('calendar', size: 20),
        ),
    ],
    body: Loader(
      load: () => Api.I.get('hr/employees'),
      builder: (c, d, reload) {
        final st = d.o('stats');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KpiStrip([
              ('موجودين', '${st.i('in')}', c.ci.success),
              (
                'متأخرين',
                '${st.i('late')}',
                st.i('late') > 0 ? c.ci.attn : null,
              ),
              ('إجازة', '${st.i('leave')}', null),
              (
                'لسه ماجوش',
                '${st.i('missing')}',
                st.i('missing') > 0 && d.b('workday') ? c.ci.danger : null,
              ),
            ]),
            const SizedBox(height: 12),
            CommandField(
              hint: 'دوّر بالاسم أو الكود',
              onChanged: (v) => setState(() => q = v.trim()),
            ),
            for (final dep in d.l('departments'))
              if (dep.l('people').any(_match)) ...[
                SectionTitle(
                  dep.s('name'),
                  count: dep.l('people').where(_match).length,
                ),
                for (final p in dep.l('people').where(_match))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _PersonRow(p),
                  ),
              ],
          ],
        );
      },
    ),
  );

  bool _match(Obj p) =>
      q.isEmpty ||
      p.s('name').contains(q) ||
      p.s('code').toLowerCase().contains(q.toLowerCase());
}

class _PersonRow extends StatelessWidget {
  const _PersonRow(this.p);
  final Obj p;
  @override
  Widget build(BuildContext context) {
    final today = p.s('today');
    final (label, col) = switch (today) {
      'in' => ('موجود ${f.time(p.t('today_in'))}', context.ci.success),
      'late' => ('متأخر ${f.time(p.t('today_in'))}', context.ci.attn),
      'out' => ('مشي', context.ci.subtle),
      'leave' => ('إجازة', context.ci.info),
      'remote' => ('من البيت', context.ci.teal),
      _ => ('لسه', context.ci.subtle),
    };
    return Panel(
      onTap: () => context.push('/hr/employees/${p.i('id')}'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          Avatar(
            p.s('name'),
            size: 40,
            online: today == 'in' || today == 'late',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.s('name'), style: context.tt.titleSmall),
                Text(
                  '${p.s('code')}${p.has('job_title') ? ' · ${p.s('job_title')}' : ''}',
                  style: context.tt.bodySmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 6, height: 6, color: col),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: context.tt.labelSmall!.copyWith(color: col),
                  ),
                ],
              ),
              if (p.i('tasks_open') > 0)
                Text(
                  '${p.i('tasks_open')} مهمة${p.i('tasks_late') > 0 ? ' · ${p.i('tasks_late')} متأخرة' : ''}',
                  style: context.tt.labelSmall!.copyWith(
                    color: p.i('tasks_late') > 0 ? context.ci.danger : null,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String month = _ym(DateTime.now());
  int? group;
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'الحضور والانصراف',
    eyebrow: 'hr.attendance',
    body: Loader(
      key: ValueKey('$month$group'),
      load: () => Api.I.get('hr/attendance', {'month': month, 'group': group}),
      builder: (c, d, reload) {
        final m = _parseYm(d.s('month', month));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => setState(
                    () => month = _ym(DateTime(m.year, m.month - 1)),
                  ),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    f.monthLabel(d.s('month', month)),
                    textAlign: TextAlign.center,
                    style: c.tt.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(
                    () => month = _ym(DateTime(m.year, m.month + 1)),
                  ),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final g in [
                    const Obj({'id': null, 'name': 'كل الأقسام'}),
                    ...d.l('departments'),
                  ])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: CiChip(
                        selected: group == (g.j['id'] as int?),
                        label: g.s('name'),
                        onSelected: (_) =>
                            setState(() => group = g.j['id'] as int?),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _Legend(),
            for (final r in d.l('rows')) ...[
              SectionTitle(
                r.o('employee').s('name'),
                action: 'الملف',
                onAction: () =>
                    c.push('/hr/employees/${r.o('employee').i('id')}'),
              ),
              MonthCalendar(
                r.l('days'),
                onTap: (day) => _edit(c, r.o('employee'), day, reload),
              ),
            ],
          ],
        );
      },
    ),
  );

  Future<void> _edit(
    BuildContext c,
    Obj emp,
    Obj day,
    Future<void> Function() reload,
  ) async {
    if (day.s('status') == 'future' || day.s('status') == 'before') return;
    final opts = {
      for (final k in ['present', 'late', 'absent', 'excused', 'remote'])
        k: lbl(attStatus, k),
    };
    final v = await pickOne(
      c,
      '${emp.s('name')} · ${f.dateShort(DateTime.tryParse(day.s('date')))}',
      opts,
      current: day.s('status'),
    );
    if (v == null || v == day.s('status') || !c.mounted) return;
    String hm(DateTime? t) =>
        t == null ? '' : '${f.two(t.hour)}:${f.two(t.minute)}';
    if (await doAction(
          c,
          () => Api.I.post('hr/attendance', {
            'user_id': emp.i('id'),
            'date': day.s('date'),
            'status': v,
            'check_in': hm(day.t('in')),
            'check_out': hm(day.t('out')),
            'note': day.s('note'),
          }),
        ) !=
        null) {
      reload();
    }
  }
}

/* ================================================================== payroll */

class PayrollScreen extends StatefulWidget {
  const PayrollScreen({super.key});
  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  String month = _ym(DateTime.now());

  @override
  Widget build(BuildContext context) => CiPage(
    title: 'المرتبات',
    eyebrow: 'hr.payroll',
    body: Loader(
      key: ValueKey(month),
      load: () => Api.I.get('hr/payroll', {'month': month}),
      builder: (c, d, reload) {
        final t = d.o('totals');
        final rows = d.l('rows');
        Future<void> run(String action, String q, {List<int>? ids}) async {
          if (!await confirm(c, q) || !c.mounted) return;
          if (await doAction(
                c,
                () => Api.I.post('hr/payroll/$action', {
                  'month': d.s('month'),
                  'ids': ids,
                }),
              ) !=
              null) {
            reload();
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => setState(() => month = d.s('prev')),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    d.s('month_label'),
                    textAlign: TextAlign.center,
                    style: c.tt.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => month = d.s('next')),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Eyebrow('net.total'),
                  const SizedBox(height: 6),
                  Text(f.money(t.d('net')), style: numStyle(c, size: 30)),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Text(
                          'أساسي ${f.money(t.d('base'), short: true)}',
                          style: c.tt.bodySmall,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '+ ${f.money(t.d('add'), short: true)}',
                          style: c.tt.bodySmall!.copyWith(color: c.ci.success),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '- ${f.money(t.d('ded'), short: true)}',
                          style: c.tt.bodySmall!.copyWith(color: c.ci.danger),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  StageTrack(
                    total: 3,
                    done:
                        t.i('paid') > 0 &&
                            t.i('draft') == 0 &&
                            t.i('approved') == 0
                        ? 3
                        : (t.i('approved') > 0 && t.i('draft') == 0 ? 2 : 1),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'مسودة ${t.i('draft')}',
                          style: c.tt.labelSmall,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'اتعتمد ${t.i('approved')}',
                          textAlign: TextAlign.center,
                          style: c.tt.labelSmall,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'اتصرف ${t.i('paid')}',
                          textAlign: TextAlign.end,
                          style: c.tt.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => run(
                      'refresh',
                      'تحسب المرتبات من جديد من الحضور والإجازات؟',
                    ),
                    child: const Text('احسب تاني'),
                  ),
                ),
                const SizedBox(width: 8),
                if (t.i('draft') > 0)
                  Expanded(
                    child: FilledButton(
                      onPressed: () => run('approve', 'تعتمد كل المسودات؟'),
                      child: const Text('اعتمد الكل'),
                    ),
                  ),
                if (t.i('draft') == 0 && t.i('approved') > 0)
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          run('paid', 'تعلّم إن المرتبات المعتمدة اتصرفت؟'),
                      child: const Text('اتصرفت'),
                    ),
                  ),
              ],
            ),
            SectionTitle('الموظفين', count: rows.length),
            for (final p in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Panel(
                  onTap: () => c.push('/hr/payslips/${p.i('id')}'),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Row(
                    children: [
                      Avatar(p.ref('employee'), size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.ref('employee'), style: c.tt.titleSmall),
                            Text(
                              '${p.s('code')} · ${p.s('department')}',
                              style: c.tt.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            f.money(p.d('net')),
                            style: numStyle(c, size: 14),
                          ),
                          if (p.d('deductions') > 0)
                            Text(
                              '- ${f.group(p.d('deductions'))}',
                              style: mono(c, size: 10.5, color: c.ci.danger),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            if (d.l('no_salary').isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${d.l('no_salary').length} موظف من غير مرتب أساسي متسجل.',
                  style: c.tt.bodySmall!.copyWith(color: c.ci.warning),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class PayslipScreen extends StatelessWidget {
  const PayslipScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) => CiPage(
    title: 'قسيمة مرتب',
    eyebrow: 'payslip #$id',
    body: Loader(
      load: () => Api.I.get('hr/payslips/$id'),
      builder: (c, r, reload) {
        final s = r.o('data');
        final a = s.o('attendance');
        final adds = s.l('lines').where((l) => l.s('group') == 'add').toList();
        final deds = s.l('lines').where((l) => l.s('group') == 'ded').toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(s.s('month_label'), style: c.tt.titleMedium),
                      const Spacer(),
                      Pill(
                        lbl(slipStatus, s.s('status')),
                        tone: s.s('status') == 'paid'
                            ? Tone.success
                            : (s.s('status') == 'approved'
                                  ? Tone.info
                                  : Tone.muted),
                      ),
                    ],
                  ),
                  Text(
                    s.ref('employee'),
                    style: c.tt.bodyMedium!.copyWith(color: c.ci.muted),
                  ),
                  const SizedBox(height: 16),
                  const Eyebrow('net'),
                  const SizedBox(height: 4),
                  Text(
                    f.money(s.d('net')),
                    style: numStyle(c, size: 34, color: c.ci.brand),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Panel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  KV('الأساسي', f.money(s.d('base')), monoValue: true),
                  for (final l in adds)
                    KV(
                      l.s('label'),
                      '+ ${f.money(l.d('amount'))}',
                      monoValue: true,
                    ),
                  for (final l in deds)
                    KV(
                      '${l.s('label')}${l.has('note') ? ' (${l.s('note')})' : ''}',
                      '- ${f.money(l.d('amount'))}',
                      monoValue: true,
                    ),
                  KV('الصافي', f.money(s.d('net')), monoValue: true),
                ],
              ),
            ),
            const SectionTitle('حضور الشهر'),
            KpiStrip([
              ('أيام شغل', '${a.i('workdays')}', null),
              ('حضور', '${a.i('present')}', c.ci.success),
              (
                'غياب',
                '${a.i('absent')}',
                a.i('absent') > 0 ? c.ci.danger : null,
              ),
              (
                'دقايق تأخير',
                '${a.i('late_minutes')}',
                a.i('late_minutes') > 0 ? c.ci.attn : null,
              ),
            ]),
            if (s.has('paid_at'))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  'اتصرف ${f.dateShort(s.t('paid_at'))}',
                  style: c.tt.bodySmall,
                ),
              ),
          ],
        );
      },
    ),
  );
}
