import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../core/fmt.dart' as f;
import '../core/theme.dart';

/* ------------------------------------------------------------------ brand */

/// The ze space mark (two arrow blades and a four-point star), drawn so it takes the theme's colours.
/// [size] is the height; the mark is wider than tall (556.8 x 455.28).
class CiMark extends StatelessWidget {
  const CiMark({super.key, this.size = 28, this.ink, this.dot});
  final double size;
  final Color? ink, dot;
  @override
  Widget build(BuildContext context) {
    final ci = context.ci;
    return CustomPaint(
      size: Size(size * 556.8 / 455.28, size),
      painter: _MarkPainter(ink ?? ci.ink, dot ?? const Color(0xFF3FE0FF)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.blades, this.star);
  final Color blades, star;
  @override
  void paint(Canvas c, Size s) {
    // viewBox 0 0 556.8 455.28 (ze space brand, zespace-icon.svg)
    final k = s.height / 455.28;
    c.save();
    c.translate((s.width - 556.8 * k) / 2, 0);
    c.scale(k);
    final arrows = Path()
      ..moveTo(270.8, 0)
      ..lineTo(0, 402.8)
      ..lineTo(270.8, 222.8)
      ..close()
      ..moveTo(286, 0)
      ..lineTo(556.8, 402.8)
      ..lineTo(286, 222.8)
      ..close();
    c.drawPath(arrows, Paint()..color = blades);
    final st = Path()
      ..moveTo(278.4, 319.28)
      ..cubicTo(299.84, 373.68, 291, 364.16, 341.4, 387.28)
      ..cubicTo(291, 410.4, 299.84, 400.88, 278.4, 455.28)
      ..cubicTo(257, 400.88, 265.8, 410.4, 215.4, 387.28)
      ..cubicTo(265.8, 364.16, 257, 373.68, 278.4, 319.28)
      ..close();
    c.drawPath(st, Paint()..color = star);
    c.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter o) => o.blades != blades || o.star != star;
}

/// The "ZE SPACE" wordmark (custom Blade lettering, viewBox 192.8 x 20). [height] is the letter height.
class CiWordmark extends StatelessWidget {
  const CiWordmark({super.key, this.height = 14, this.color, this.accent});
  final double height;
  final Color? color, accent;
  @override
  Widget build(BuildContext context) {
    final ci = context.ci;
    return Semantics(
      label: 'ze space',
      child: CustomPaint(
        size: Size(height * 192.8 / 20, height),
        painter: _WordmarkPainter(color ?? ci.ink, accent ?? (ci.dark ? const Color(0xFF9DCCDC) : ci.brand)),
      ),
    );
  }
}

class _WordmarkPainter extends CustomPainter {
  _WordmarkPainter(this.ink, this.accent);
  final Color ink, accent;
  static const _letters = [
    'M3.2 0H22V4.4L7.2 15.6H22V16.8L18.8 20H0V15.6L14.8 4.4H0V3.2L3.2 0Z',
    'M30.4 0H49.2V4.4H31.6V7.8H45.6V12.2H31.6V15.6H49.2V16.8L46 20H27.2V3.2L30.4 0Z',
    'M65.2 0H84V4.4H66.4V7.8H80.8L84 11V16.8L80.8 20H62V15.6H79.6V12.2H65.2L62 9V3.2L65.2 0Z',
    'M92.4 0H108L111.2 3.2V9L108 12.2H93.6V20H89.2V3.2L92.4 0ZM93.6 4.4V7.8H106.8V4.4H93.6Z',
    'M119.6 0H135.2L138.4 3.2V20H134V12.8H120.8V20H116.4V3.2L119.6 0ZM120.8 4.4V8.4H134V4.4H120.8Z',
    'M146.8 0H165.6V4.4H148V15.6H165.6V16.8L162.4 20H146.8L143.6 16.8V3.2L146.8 0Z',
    'M174 0H192.8V4.4H175.2V7.8H189.2V12.2H175.2V15.6H192.8V16.8L189.6 20H170.8V3.2L174 0Z',
  ];
  static final Path _path = () {
    final p = Path()..fillType = PathFillType.evenOdd;
    for (final d in _letters) {
      _addSvg(p, d);
    }
    return p;
  }();

  /// Absolute M/L/H/V/Z commands only (all the wordmark needs).
  static void _addSvg(Path p, String d) {
    final re = RegExp(r'([MLHVZ])([^MLHVZ]*)');
    double x = 0, y = 0;
    for (final m in re.allMatches(d)) {
      final cmd = m.group(1)!;
      final n = RegExp(r'-?[0-9.]+').allMatches(m.group(2)!).map((e) => double.parse(e.group(0)!)).toList();
      switch (cmd) {
        case 'M':
          x = n[0]; y = n[1]; p.moveTo(x, y);
          for (var i = 2; i + 1 < n.length; i += 2) { x = n[i]; y = n[i + 1]; p.lineTo(x, y); }
        case 'L':
          for (var i = 0; i + 1 < n.length; i += 2) { x = n[i]; y = n[i + 1]; p.lineTo(x, y); }
        case 'H':
          for (final v in n) { x = v; p.lineTo(x, y); }
        case 'V':
          for (final v in n) { y = v; p.lineTo(x, y); }
        case 'Z':
          p.close();
      }
    }
  }

  @override
  void paint(Canvas c, Size s) {
    final k = s.height / 20;
    c.save();
    c.scale(k);
    c.drawPath(_path, Paint()..color = ink);
    c.drawPath(Path()..moveTo(0, 0)..lineTo(3.2, 0)..lineTo(0, 3.2)..close(), Paint()..color = accent);
    c.restore();
  }

  @override
  bool shouldRepaint(_WordmarkPainter o) => o.ink != ink || o.accent != accent;
}

/// Mark + wordmark side by side (always left-to-right).
class CiLogo extends StatelessWidget {
  const CiLogo({super.key, this.height = 28});
  final double height;
  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          CiMark(size: height * .85),
          SizedBox(width: height * .3),
          CiWordmark(height: height * .4),
        ]),
      );
}

/// Brand line icons (brand icon set), coloured like text.
class CiIcon extends StatelessWidget {
  const CiIcon(this.name, {super.key, this.size = 22, this.color});
  final String name;
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? context.ci.ink;
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
    );
  }
}

/// Small blinking block caret, the brand's "cursor".
class Caret extends StatefulWidget {
  const Caret({super.key, this.height = 14, this.width = 7});
  final double height, width;
  @override
  State<Caret> createState() => _CaretState();
}

class _CaretState extends State<Caret> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    builder: (_, _) => Opacity(
      opacity: MediaQuery.of(context).disableAnimations || _a.value < .5
          ? 1
          : 0,
      child: Container(
        width: widget.width,
        height: widget.height,
        color: context.ci.brand,
      ),
    ),
  );
}

/* ------------------------------------------------------------------ text bits */

TextStyle mono(
  BuildContext c, {
  double size = 12,
  Color? color,
  FontWeight w = FontWeight.w500,
}) => TextStyle(
  fontFamily: kMono,
  fontSize: size,
  color: color ?? c.ci.subtle,
  fontWeight: w,
  height: 1.3,
);

TextStyle numStyle(
  BuildContext c, {
  double size = 22,
  Color? color,
  FontWeight w = FontWeight.w600,
}) => TextStyle(
  fontFamily: kDisplay,
  fontSize: size,
  color: color ?? c.ci.ink,
  fontWeight: w,
  height: 1.15,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// "■ label" small mono eyebrow above titles.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: color ?? context.ci.brand,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          text,
          style: mono(context, size: 11.5, color: context.ci.subtle),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

/* ------------------------------------------------------------------ tones + pills */

enum Tone { brand, info, attn, danger, warning, muted, success }

(Color, Color) toneColors(BuildContext c, Tone t) => switch (t) {
  Tone.brand => (c.ci.brand, c.ci.brandSoft),
  Tone.success => (c.ci.success, c.ci.successSoft),
  Tone.info => (c.ci.info, c.ci.infoSoft),
  Tone.attn => (c.ci.attn, c.ci.attnSoft),
  Tone.danger => (c.ci.danger, c.ci.dangerSoft),
  Tone.warning => (c.ci.warning, c.ci.warningSoft),
  Tone.muted => (c.ci.muted, c.ci.sunken),
};

class Pill extends StatelessWidget {
  const Pill(
    this.text, {
    super.key,
    this.tone = Tone.muted,
    this.dense = false,
  });
  final String text;
  final Tone tone;
  final bool dense;
  @override
  Widget build(BuildContext context) {
    final (fg, bg) = toneColors(context, tone);
    return Semantics(
      label: 'الحالة: $text',
      value: text,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 6 : 8,
          vertical: dense ? 2 : 3.5,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: fg,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontFamily: kFont,
                fontSize: dense ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: fg,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Tone taskTone(String s) => switch (s) {
  'doing' => Tone.info,
  'review' => Tone.attn,
  'done' => Tone.success,
  _ => Tone.muted,
};
Tone priorityTone(String s) => switch (s) {
  'critical' || 'urgent' => Tone.danger,
  'high' => Tone.attn,
  _ => Tone.muted,
};
Tone ticketTone(String s) => switch (s) {
  'open' => Tone.info,
  'progress' => Tone.brand,
  'waiting' => Tone.warning,
  'resolved' => Tone.success,
  _ => Tone.muted,
};
Tone leaveTone(String s) => switch (s) {
  'pending' => Tone.warning,
  'approved' => Tone.success,
  'rejected' => Tone.danger,
  _ => Tone.muted,
};
Tone invoiceTone(String s) => switch (s) {
  'paid' => Tone.success,
  'partial' => Tone.info,
  'sent' => Tone.attn,
  _ => Tone.muted,
};

/* ------------------------------------------------------------------ surfaces */

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.border,
    this.semanticLabel,
    this.isButton = false,
  });
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color, border;
  final String? semanticLabel;
  final bool isButton;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(12);
    final panel = Material(
      color: color ?? context.ci.surface,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: BorderSide(color: border ?? context.ci.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: Padding(padding: padding, child: child),
      ),
    );

    // Add semantics if tappable
    if (onTap != null) {
      return Semantics(
        label: semanticLabel,
        button: isButton,
        onTap: onTap,
        child: panel,
      );
    }

    return panel;
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.action,
    this.onAction,
    this.count,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final int? count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
    child: Row(
      children: [
        Text(title, style: context.tt.titleMedium),
        if (count != null) ...[
          const SizedBox(width: 8),
          Text('$count', style: mono(context, size: 12)),
        ],
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action!,
              style: context.tt.labelMedium!.copyWith(color: context.ci.brand),
            ),
          ),
      ],
    ),
  );
}

/// Rounded-square initials avatar.
class Avatar extends StatelessWidget {
  const Avatar(
    this.name, {
    super.key,
    this.size = 36,
    this.online = false,
    this.group = false,
  });
  final String name;
  final double size;
  final bool online, group;
  @override
  Widget build(BuildContext context) {
    final hue = name.runes.fold<int>(0, (a, b) => a + b) % 5;
    final palette = [
      context.ci.brand,
      context.ci.teal,
      context.ci.info,
      context.ci.attn,
      context.ci.warning,
    ];
    final fg = palette[hue];

    // Build semantic label
    String semanticLabel = group ? 'مجموعة $name' : name;
    if (online) {
      semanticLabel += ' متصل الآن';
    }

    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fg.withValues(alpha: context.ci.dark ? .12 : .14),
                borderRadius: BorderRadius.circular(size * .28),
                border: Border.all(color: fg.withValues(alpha: .28)),
              ),
              child: group
                  ? Icon(Icons.tag_rounded, size: size * .5, color: fg)
                  : Text(
                      f.initials(name),
                      style: TextStyle(
                        fontFamily: kFont,
                        fontWeight: FontWeight.w700,
                        fontSize: size * .36,
                        color: fg,
                        height: 1,
                      ),
                    ),
            ),
            if (online)
              Semantics(
                label: 'متصل',
                child: PositionedDirectional(
                  end: -1,
                  bottom: -1,
                  child: Container(
                    width: size * .3,
                    height: size * .3,
                    decoration: BoxDecoration(
                      color: context.ci.brand,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: context.ci.surface, width: 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Segmented 4px progress / stage track.
class StageTrack extends StatelessWidget {
  const StageTrack({
    super.key,
    required this.total,
    required this.done,
    this.color,
    this.height = 4,
  });
  final int total, done;
  final Color? color;
  final double height;
  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(
      total,
      (i) => Expanded(
        child: Container(
          height: height,
          margin: EdgeInsetsDirectional.only(end: i == total - 1 ? 0 : 3),
          decoration: BoxDecoration(
            color: i < done ? (color ?? context.ci.brand) : context.ci.line,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ),
    ),
  );
}

class Bar extends StatelessWidget {
  const Bar(this.value, {super.key, this.color, this.height = 4});
  final double value; // 0..1
  final Color? color;
  final double height;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: SizedBox(
      height: height,
      child: Stack(
        children: [
          Container(color: context.ci.line),
          FractionallySizedBox(
            widthFactor: value.clamp(0, 1).toDouble(),
            alignment: AlignmentDirectional.centerStart,
            child: Container(color: color ?? context.ci.brand),
          ),
        ],
      ),
    ),
  );
}

/// A row of numbers: the brand's KPI strip (no boxes, thin dividers).
class KpiStrip extends StatelessWidget {
  const KpiStrip(this.items, {super.key});
  final List<(String label, String value, Color? color)> items;
  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: IntrinsicHeight(
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) VerticalDivider(width: 1, color: context.ci.line),
            Expanded(
              child: Column(
                children: [
                  Text(
                    items[i].$2,
                    style: numStyle(context, size: 21, color: items[i].$3),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    items[i].$1,
                    style: context.tt.labelSmall,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

final _latin = RegExp(r'^[\x20-\x7E]+$');

class KV extends StatelessWidget {
  const KV(this.k, this.v, {super.key, this.monoValue = false, this.onTap});
  final String k;
  final String v;
  final bool monoValue;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(k, style: context.tt.bodySmall)),
          // phone numbers, e-mails, codes: keep them left-to-right inside the Arabic line ("+20 10..." not "10... 20+")
          Expanded(
            child: Text(
              v.isEmpty ? '—' : (_latin.hasMatch(v) ? '\u2066$v\u2069' : v),
              style: monoValue
                  ? mono(context, size: 13, color: context.ci.ink)
                  : context.tt.bodyMedium!.copyWith(
                      color: onTap != null ? context.ci.brand : null,
                    ),
            ),
          ),
        ],
      ),
    ),
  );
}

/* ------------------------------------------------------------------ states */

class EmptyState extends StatelessWidget {
  const EmptyState(this.title, {super.key, this.body, this.icon = 'check'});
  final String title;
  final String? body;
  final String icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: context.ci.sunken,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.ci.line),
          ),
          alignment: Alignment.center,
          child: CiIcon(icon, color: context.ci.subtle),
        ),
        const SizedBox(height: 16),
        Text(title, style: context.tt.titleSmall, textAlign: TextAlign.center),
        if (body != null) ...[
          const SizedBox(height: 6),
          Text(body!, style: context.tt.bodySmall, textAlign: TextAlign.center),
        ],
      ],
    ),
  );
}

class ErrorState extends StatelessWidget {
  const ErrorState(this.message, {super.key, this.onRetry});
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.ci.sunken,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: context.ci.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '> ',
                style: mono(context, size: 13, color: context.ci.brand),
              ),
              Flexible(
                child: Text(
                  'error: $message',
                  style: mono(context, size: 12.5, color: context.ci.danger),
                ),
              ),
            ],
          ),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('حاول تاني'),
          ),
        ],
      ],
    ),
  );
}

/// Grey placeholder blocks while loading.
class Skeleton extends StatefulWidget {
  const Skeleton({super.key, this.rows = 6});
  final int rows;
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween(begin: .45, end: 1.0).animate(_a),
    child: Column(
      children: List.generate(
        widget.rows,
        (i) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          height: i == 0 ? 92 : 64,
          decoration: BoxDecoration(
            color: context.ci.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.ci.line),
          ),
        ),
      ),
    ),
  );
}

void toast(BuildContext context, String msg, {bool error = false}) {
  if (msg.isEmpty) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              width: 6,
              height: 6,
              color: error ? context.ci.danger : context.ci.brand,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
        duration: Duration(milliseconds: error ? 4200 : 2600),
      ),
    );
}

/// Filter / choice chip in the brand's style. Our own widget so the text is always readable in both themes.
class CiChip extends StatelessWidget {
  const CiChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  @override
  Widget build(BuildContext context) {
    final c = context.ci;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.brandSoft : c.sunken,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: selected ? c.brand.withValues(alpha: .55) : c.line,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => onSelected(!selected),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Text(
                label,
                style: context.tt.labelMedium!.copyWith(
                  color: selected ? c.brand : c.ink,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
