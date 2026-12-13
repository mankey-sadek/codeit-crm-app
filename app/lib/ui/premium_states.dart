/// Premium Loading & Empty States Components
/// Professional UI/UX at Senior Level

import 'package:material_ui/material_ui.dart';

import '../core/brand_system.dart';
import '../core/constants.dart';
import '../core/theme.dart';

// ============================================================================
// 💫 SHIMMER EFFECT
// ============================================================================

/// Professional shimmer effect for skeleton loaders
class ShimmerEffect extends StatefulWidget {
  const ShimmerEffect({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.duration = const Duration(milliseconds: 1500),
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration duration;

  @override
  State<ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
    
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.baseColor ?? context.ci.sunken;
    final highlightColor = widget.highlightColor ??
        context.ci.sunken.withValues(alpha: context.ci.dark ? 0.3 : 0.5);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ].map((e) => e.clamp(0.0, 1.0)).toList(),
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

// ============================================================================
// 💀 SKELETON LOADERS
// ============================================================================

/// Skeleton loader for list items
class SkeletonListItem extends StatelessWidget {
  const SkeletonListItem({super.key, this.hasAvatar = true, this.lines = 2});

  final bool hasAvatar;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Container(
        margin: EdgeInsets.only(bottom: Spacing.sm),
        padding: EdgeInsets.all(Spacing.md),
        decoration: BoxDecoration(
          color: context.ci.sunken,
          borderRadius: BorderRadius.circular(BrandRadius.lg),
          border: Border.all(
            color: context.ci.line.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasAvatar) ...[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: context.ci.line,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              SizedBox(width: Spacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 16,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.ci.line,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  SizedBox(height: Spacing.xs),
                  for (var i = 0; i < lines; i++) ...[
                    Container(
                      height: 12,
                      width: i == lines - 1 ? 150.0 : double.infinity,
                      decoration: BoxDecoration(
                        color: context.ci.line.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    if (i < lines - 1) SizedBox(height: Spacing.xs),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton loader for card grid
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      child: Container(
        padding: EdgeInsets.all(Spacing.md),
        decoration: BoxDecoration(
          color: context.ci.sunken,
          borderRadius: BorderRadius.circular(BrandRadius.lg),
          border: Border.all(
            color: context.ci.line.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 20,
              width: 100,
              decoration: BoxDecoration(
                color: context.ci.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            SizedBox(height: Spacing.sm),
            Container(
              height: 32,
              width: 60,
              decoration: BoxDecoration(
                color: context.ci.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            SizedBox(height: Spacing.xs),
            Container(
              height: 12,
              width: 80,
              decoration: BoxDecoration(
                color: context.ci.line.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full screen skeleton loader
class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({
    super.key,
    this.itemCount = 5,
    this.hasAvatar = true,
  });

  final int itemCount;
  final bool hasAvatar;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.all(Spacing.md),
      itemCount: itemCount,
      itemBuilder: (context, index) => SkeletonListItem(
        hasAvatar: hasAvatar,
        lines: 2,
      ),
    );
  }
}

// ============================================================================
// 🎨 PREMIUM EMPTY STATES
// ============================================================================

/// Premium empty state with illustration and action
class PremiumEmptyState extends StatelessWidget {
  const PremiumEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.illustrationColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? illustrationColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Premium illustration
            TweenAnimationBuilder<double>(
              duration: BrandAnimations.medium,
              tween: Tween(begin: 0, end: 1),
              builder: (context, value, child) => Transform.scale(
                scale: 0.8 + (value * 0.2),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              ),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      (illustrationColor ?? context.ci.brand)
                          .withValues(alpha: 0.15),
                      (illustrationColor ?? context.ci.brand)
                          .withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 56,
                  color: illustrationColor ?? context.ci.muted,
                ),
              ),
            ),

            SizedBox(height: Spacing.lg),

            // Title
            Text(
              title,
              style: context.tt.titleLarge?.copyWith(
                fontWeight: BrandTypography.bold,
                letterSpacing: BrandTypography.spacingNormal,
              ),
              textAlign: TextAlign.center,
            ),

            if (subtitle != null) ...[
              SizedBox(height: Spacing.sm),
              Text(
                subtitle!,
                style: context.tt.bodyMedium?.copyWith(
                  color: context.ci.muted,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ],

            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: Spacing.lg),
              Container(
                decoration: BoxDecoration(
                  gradient: BrandGradients.brand,
                  borderRadius: BorderRadius.circular(BrandRadius.md),
                  boxShadow: BrandShadows.glow(context.ci.brand),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onAction,
                    borderRadius: BorderRadius.circular(BrandRadius.md),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: Spacing.lg,
                        vertical: Spacing.md,
                      ),
                      child: Text(
                        actionLabel!,
                        style: TextStyle(
                          fontFamily: kFont,
                          fontSize: BrandTypography.bodyMedium,
                          fontWeight: BrandTypography.semiBold,
                          color: context.ci.onBrand,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact empty state for smaller sections
class CompactEmptyState extends StatelessWidget {
  const CompactEmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.color,
  });

  final IconData icon;
  final String message;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.ci.sunken.withValues(alpha: 0.5),
            context.ci.sunken.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(BrandRadius.lg),
        border: Border.all(
          color: context.ci.line.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(Spacing.sm),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  (color ?? context.ci.muted).withValues(alpha: 0.15),
                  (color ?? context.ci.muted).withValues(alpha: 0.05),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 24,
              color: color ?? context.ci.muted,
            ),
          ),
          SizedBox(width: Spacing.md),
          Expanded(
            child: Text(
              message,
              style: context.tt.bodyMedium?.copyWith(
                color: context.ci.muted,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 🔄 LOADING INDICATORS
// ============================================================================

/// Premium circular loader with brand colors
class PremiumLoader extends StatelessWidget {
  const PremiumLoader({
    super.key,
    this.size = 40,
    this.message,
  });

  final double size;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(context.ci.brand),
            ),
          ),
          if (message != null) ...[
            SizedBox(height: Spacing.md),
            Text(
              message!,
              style: context.tt.bodySmall?.copyWith(
                color: context.ci.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Linear progress with brand colors
class PremiumProgress extends StatelessWidget {
  const PremiumProgress({super.key, this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 4,
      decoration: BoxDecoration(
        color: context.ci.sunken,
        borderRadius: BorderRadius.circular(2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: LinearProgressIndicator(
          value: value,
          valueColor: AlwaysStoppedAnimation<Color>(context.ci.brand),
          backgroundColor: Colors.transparent,
        ),
      ),
    );
  }
}
