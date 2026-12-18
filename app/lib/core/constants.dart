/// Brand Design System - Spacing, Typography, Colors
/// Created for professional, consistent UI/UX at Senior level

import 'package:material_ui/material_ui.dart';

// ============================================================================
// SPACING SYSTEM - 8px Grid
// ============================================================================

/// Professional spacing system based on 8px grid
/// Usage: Spacing.sm, Spacing.md, etc.
class Spacing {
  Spacing._(); // Private constructor - prevent instantiation

  /// Micro spacing - 4px
  /// Use for: very tight spacing, related items
  static const double micro = 4.0;

  /// Extra small - 8px  
  /// Use for: compact spacing, chip gaps
  static const double xs = 8.0;

  /// Small - 12px
  /// Use for: small gaps, icon-text spacing
  static const double sm = 12.0;

  /// Medium - 16px (default)
  /// Use for: standard spacing, padding
  static const double md = 16.0;

  /// Large - 24px
  /// Use for: section spacing, card padding
  static const double lg = 24.0;

  /// Extra large - 32px
  /// Use for: major sections, screen padding
  static const double xl = 32.0;

  /// 2X Large - 40px
  /// Use for: hero spacing, major separations
  static const double xxl = 40.0;

  /// 3X Large - 48px
  /// Use for: very large gaps
  static const double xxxl = 48.0;
}

// ============================================================================
// BORDER RADIUS SYSTEM
// ============================================================================

/// Professional border radius system
/// Note: Use BrandRadius from brand_system.dart for new code
/// This is kept for backwards compatibility
class AppRadius {
  AppRadius._();

  /// Extra small - 6px
  static const double xs = 6.0;

  /// Small - 8px
  static const double sm = 8.0;

  /// Medium - 12px (default)
  static const double md = 12.0;

  /// Large - 16px
  static const double lg = 16.0;

  /// Extra large - 20px
  static const double xl = 20.0;

  /// 2X Large - 24px
  static const double xxl = 24.0;

  /// Circle/Pill - 999px
  static const double pill = 999.0;
}

// ============================================================================
// ICON SIZES
// ============================================================================

/// Professional icon size system
class IconSize {
  IconSize._();

  /// Extra small - 14px
  static const double xs = 14.0;

  /// Small - 16px
  static const double sm = 16.0;

  /// Medium - 20px (default)
  static const double md = 20.0;

  /// Large - 24px
  static const double lg = 24.0;

  /// Extra large - 32px
  static const double xl = 32.0;

  /// 2X Large - 40px
  static const double xxl = 40.0;
}

// ============================================================================
// ELEVATION / SHADOW SYSTEM
// ============================================================================

/// Professional elevation levels
class Elevation {
  Elevation._();

  static const double none = 0;
  static const double sm = 1;
  static const double md = 2;
  static const double lg = 4;
  static const double xl = 8;
}

// ============================================================================
// ANIMATION DURATIONS
// ============================================================================

/// Professional animation duration system
class AnimDuration {
  AnimDuration._();

  /// Fast - 150ms (micro-interactions)
  static const Duration fast = Duration(milliseconds: 150);

  /// Normal - 250ms (default)
  static const Duration normal = Duration(milliseconds: 250);

  /// Medium - 350ms
  static const Duration medium = Duration(milliseconds: 350);

  /// Slow - 500ms (page transitions)
  static const Duration slow = Duration(milliseconds: 500);
}

// ============================================================================
// BRAND SECTION COLORS
// ============================================================================

/// Section-specific accent colors for better visual hierarchy
class SectionColors {
  SectionColors._();

  /// ze space: one identity, so every section uses the brand colour (Mahmoud, 2026-12-18).
  /// Cyan on dark, navy on light; set from the app root whenever the theme changes.
  static bool dark = true;

  static Color get _brand => dark ? const Color(0xFF3FE0FF) : const Color(0xFF054568);
  /// Text/icons on a brand-coloured fill.
  static Color get on => dark ? const Color(0xFF04202E) : const Color(0xFFFFFFFF);
  static Color get _soft => dark ? const Color(0xFF0A3A58) : const Color(0xFFE6EEF3);

  static Color get salesPrimary => _brand;
  static Color get salesSoft => _soft;
  static Color get hrPrimary => _brand;
  static Color get hrSoft => _soft;
  static Color get tasksPrimary => _brand;
  static Color get tasksSoft => _soft;
  static Color get projectsPrimary => _brand;
  static Color get projectsSoft => _soft;
  static Color get ticketsPrimary => _brand;
  static Color get ticketsSoft => _soft;
  static Color get chatPrimary => _brand;
  static Color get chatSoft => _soft;

  // Aliases for shorter access (compatibility)
  static Color get sales => _brand;
  static Color get hr => _brand;
  static Color get tasks => _brand;
  static Color get projects => _brand;
  static Color get tickets => _brand;
  static Color get chat => _brand;
}

// ============================================================================
// TYPOGRAPHY WEIGHTS
// ============================================================================

/// Typography weight scale
class FontWeights {
  FontWeights._();

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;
}

// ============================================================================
// LETTER SPACING SCALE
// ============================================================================

/// Letter spacing scale for better typography
class LetterSpacing {
  LetterSpacing._();

  static const double tight = -0.8;
  static const double normal = -0.3;
  static const double wide = 0.0;
}

// ============================================================================
// RESPONSIVE BREAKPOINTS
// ============================================================================

/// Responsive breakpoints for adaptive layouts
class Breakpoints {
  Breakpoints._();

  static const double mobile = 360;
  static const double tablet = 600;
  static const double desktop = 1024;
}

// ============================================================================
// HELPER EXTENSIONS
// ============================================================================

extension SpacingExtension on double {
  /// Convert spacing value to SizedBox
  SizedBox get heightBox => SizedBox(height: this);
  SizedBox get widthBox => SizedBox(width: this);
  
  /// Convert spacing to EdgeInsets
  EdgeInsets get padAll => EdgeInsets.all(this);
  EdgeInsets get padH => EdgeInsets.symmetric(horizontal: this);
  EdgeInsets get padV => EdgeInsets.symmetric(vertical: this);
}

extension ContextExtensions on BuildContext {
  /// Screen size helpers
  double get width => MediaQuery.of(this).size.width;
  double get height => MediaQuery.of(this).size.height;
  
  /// Responsive helpers
  bool get isMobile => width < Breakpoints.mobile;
  bool get isTablet => width >= Breakpoints.mobile && width < Breakpoints.tablet;
  bool get isDesktop => width >= Breakpoints.tablet;
}
