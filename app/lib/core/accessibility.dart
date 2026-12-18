import 'package:material_ui/material_ui.dart';

/// Accessibility Utilities
/// Enhances app accessibility for all users

class AccessibilityHelper {
  /// Semantic labels for screen readers
  static const semanticLabels = {
    'home': 'الصفحة الرئيسية',
    'tasks': 'المهام',
    'chat': 'المحادثات',
    'profile': 'الملف الشخصي',
    'more': 'المزيد',
    'search': 'بحث',
    'notifications': 'الإشعارات',
    'settings': 'الإعدادات',
  };

  /// Minimum touch target size (48x48 dp)
  static const double minTouchTarget = 48.0;

  /// Check if touch target is accessible
  static bool isAccessibleTouchTarget(double width, double height) {
    return width >= minTouchTarget && height >= minTouchTarget;
  }

  /// Wrap widget with semantic label
  static Widget withSemantics({
    required Widget child,
    required String label,
    String? hint,
    bool button = false,
    bool link = false,
    VoidCallback? onTap,
  }) {
    return Semantics(
      label: label,
      hint: hint,
      button: button,
      link: link,
      onTap: onTap,
      child: child,
    );
  }

  /// Create accessible button
  static Widget accessibleButton({
    required Widget child,
    required VoidCallback onPressed,
    required String semanticLabel,
    String? tooltip,
  }) {
    return Semantics(
      label: semanticLabel,
      button: true,
      enabled: true,
      child: Tooltip(
        message: tooltip ?? semanticLabel,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            constraints: BoxConstraints(
              minWidth: minTouchTarget,
              minHeight: minTouchTarget,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Accessible Text Scaling
class ScalableText extends StatelessWidget {
  const ScalableText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      textScaleFactor: MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.3),
    );
  }
}
