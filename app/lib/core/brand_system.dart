/// 🎨 CODE IT CRM - BRAND DESIGN SYSTEM
/// Professional UI/UX Guidelines at Senior Level
/// 
/// This file contains the complete brand identity system including:
/// - Color palette with section-specific accents
/// - Typography scale with proper weights and spacing
/// - Component styling guidelines
/// - Animation standards
/// - Spacing and layout rules

import 'package:material_ui/material_ui.dart';

// ============================================================================
// 🎨 BRAND COLORS - UNIFIED PALETTE
// ============================================================================

/// Main brand color palette - Navy + Cyan identity
class BrandColors {
  BrandColors._();

  // Primary Brand Colors
  static const Color primary = Color(0xFF3FE0FF); // ze space cyan - main brand
  static const Color primaryDark = Color(0xFF054568); // ze space navy brand (light mode)
  static const Color primaryLight = Color(0xFF9DCCDC); // ze space ice

  // Secondary Brand Colors
  static const Color secondary = Color(0xFF02151F); // ze space navy deep
  static const Color secondaryLight = Color(0xFF072B43); // ze space navy surface

  // Accent Colors by Section
  static const Color sales = Color(0xFF3FE0FF); // ze space brand (one identity)
  static const Color salesSoft = Color(0xFFE6EEF3);

  static const Color hr = Color(0xFF3FE0FF); // ze space brand (one identity)
  static const Color hrSoft = Color(0xFFE6EEF3);

  static const Color tasks = Color(0xFF3FE0FF); // ze space brand (one identity)
  static const Color tasksSoft = Color(0xFFE6EEF3);

  static const Color projects = Color(0xFF3FE0FF); // ze space brand (one identity)
  static const Color projectsSoft = Color(0xFFE6EEF3);

  static const Color tickets = Color(0xFF3FE0FF); // ze space brand (one identity)
  static const Color ticketsSoft = Color(0xFFE6EEF3);

  static const Color chat = Color(0xFF3FE0FF); // ze space brand (one identity)
  static const Color chatSoft = Color(0xFFE6EEF3);

  // Status Colors
  static const Color success = Color(0xFF10B981); // Emerald
  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color danger = Color(0xFFEF4444); // Red
  static const Color info = Color(0xFF3B82F6); // Blue

  // Neutral Colors (Dark Mode)
  static const Color darkBg = Color(0xFF02151F);
  static const Color darkSurface = Color(0xFF072B43);
  static const Color darkLine = Color(0xFF134B6E);

  // Neutral Colors (Light Mode)
  static const Color lightBg = Color(0xFFF6F7F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightLine = Color(0xFFDCE0E3);
}

// ============================================================================
// 📝 TYPOGRAPHY SYSTEM
// ============================================================================

/// Professional typography scale with proper hierarchy
class BrandTypography {
  BrandTypography._();

  // Font Families
  static const String primary = 'Tajawal'; // Body text
  static const String display = 'Tajawal'; // Headlines
  static const String mono = 'FiraCode'; // Code/Numbers

  // Font Sizes
  static const double displayLarge = 32.0; // Hero text
  static const double displayMedium = 28.0; // Page titles
  static const double displaySmall = 24.0; // Section headers

  static const double headlineLarge = 20.0;
  static const double headlineMedium = 18.0;
  static const double headlineSmall = 16.0;

  static const double titleLarge = 16.0;
  static const double titleMedium = 14.0;
  static const double titleSmall = 13.0;

  static const double bodyLarge = 15.0;
  static const double bodyMedium = 14.0;
  static const double bodySmall = 13.0;

  static const double labelLarge = 13.0;
  static const double labelMedium = 12.0;
  static const double labelSmall = 11.0;

  // Font Weights
  static const FontWeight black = FontWeight.w900; // Extra bold headlines
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight bold = FontWeight.w700; // Headings
  static const FontWeight semiBold = FontWeight.w600; // Titles
  static const FontWeight medium = FontWeight.w500; // Labels
  static const FontWeight regular = FontWeight.w400; // Body

  // Letter Spacing
  static const double spacingTight = -0.8; // Display text
  static const double spacingNormal = -0.3; // Headlines
  static const double spacingWide = 0.0; // Body text

  // Line Height
  static const double lineHeightTight = 1.2; // Display
  static const double lineHeightNormal = 1.4; // Titles
  static const double lineHeightRelaxed = 1.6; // Body
}

// ============================================================================
// 📏 SPACING SCALE (8px Grid)
// ============================================================================

class BrandSpacing {
  BrandSpacing._();

  static const double micro = 4.0; // 0.5x
  static const double xs = 8.0; // 1x
  static const double sm = 12.0; // 1.5x
  static const double md = 16.0; // 2x (baseline)
  static const double lg = 24.0; // 3x
  static const double xl = 32.0; // 4x
  static const double xxl = 40.0; // 5x
  static const double xxxl = 48.0; // 6x
  
  // Aliases for compatibility (padding naming)
  static const double paddingMicro = micro;
  static const double paddingXs = xs;
  static const double paddingSm = sm;
  static const double paddingMd = md;
  static const double paddingLg = lg;
  static const double paddingXl = xl;
  static const double paddingXxl = xxl;
  static const double paddingXxxl = xxxl;
}

// ============================================================================
// 🔲 BORDER RADIUS
// ============================================================================

class BrandRadius {
  BrandRadius._();

  static const double xs = 6.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double pill = 999.0;
}

// ============================================================================
// ✨ SHADOWS & ELEVATION
// ============================================================================

class BrandShadows {
  BrandShadows._();

  /// Small shadow for subtle depth
  static List<BoxShadow> small(Color color, {double opacity = 0.08}) => [
        BoxShadow(
          color: color.withValues(alpha: opacity),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  /// Medium shadow for cards
  static List<BoxShadow> medium(Color color, {double opacity = 0.12}) => [
        BoxShadow(
          color: color.withValues(alpha: opacity),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: color.withValues(alpha: opacity * 0.5),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  /// Large shadow for elevated elements
  static List<BoxShadow> large(Color color, {double opacity = 0.16}) => [
        BoxShadow(
          color: color.withValues(alpha: opacity),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: color.withValues(alpha: opacity * 0.5),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  /// Brand glow effect
  static List<BoxShadow> glow(Color brandColor, {double intensity = 0.3}) => [
        BoxShadow(
          color: brandColor.withValues(alpha: intensity),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: brandColor.withValues(alpha: intensity * 0.6),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
}

// ============================================================================
// 🎬 ANIMATION STANDARDS
// ============================================================================

class BrandAnimations {
  BrandAnimations._();

  // Durations
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration medium = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);

  // Aliases for compatibility
  static const Duration durationInstant = instant;
  static const Duration durationFast = fast;
  static const Duration durationNormal = normal;
  static const Duration durationMedium = medium;
  static const Duration durationSlow = slow;
  static const Duration durationVerySlow = verySlow;

  // Curves
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve easeOutCubic = Curves.easeOutCubic;
  static const Curve elasticOut = Curves.elasticOut;
  static const Curve bounceOut = Curves.bounceOut;
  
  // Aliases for compatibility
  static const Curve curveEaseOut = easeOut;
  static const Curve curveEaseInOut = easeInOut;
  static const Curve curveSmooth = easeOutCubic;
  static const Curve curveElastic = elasticOut;
  static const Curve curveBounce = bounceOut;
}

// ============================================================================
// 📱 COMPONENT SIZES
// ============================================================================

class ComponentSizes {
  ComponentSizes._();

  // Buttons
  static const double buttonHeightSmall = 36.0;
  static const double buttonHeightMedium = 44.0;
  static const double buttonHeightLarge = 52.0;

  // Input Fields
  static const double inputHeight = 48.0;

  // Icons
  static const double iconSmall = 16.0;
  static const double iconMedium = 20.0;
  static const double iconLarge = 24.0;
  static const double iconXLarge = 32.0;

  // Avatars
  static const double avatarSmall = 32.0;
  static const double avatarMedium = 40.0;
  static const double avatarLarge = 48.0;
  static const double avatarXLarge = 64.0;

  // Touch Targets (Minimum 48x48 for accessibility)
  static const double minTouchTarget = 48.0;
}

// ============================================================================
// 🎯 BRAND GUIDELINES - USAGE EXAMPLES
// ============================================================================

/// Professional styling guidelines for common components
class BrandGuidelines {
  BrandGuidelines._();

  /// Card styling
  static BoxDecoration card(Color surface, Color line, {bool elevated = false}) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          surface,
          surface.withValues(alpha: 0.5),
        ],
      ),
      borderRadius: BorderRadius.circular(BrandRadius.lg),
      border: Border.all(
        color: line.withValues(alpha: 0.5),
        width: 1,
      ),
      boxShadow: elevated ? BrandShadows.medium(Colors.black) : null,
    );
  }

  /// Button styling
  static BoxDecoration primaryButton(Color brandColor) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          brandColor,
          brandColor.withValues(alpha: 0.85),
        ],
      ),
      borderRadius: BorderRadius.circular(BrandRadius.md),
      boxShadow: BrandShadows.glow(brandColor),
    );
  }

  /// Input field styling
  static BoxDecoration inputField(Color sunken, Color line) {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: [
          sunken.withValues(alpha: 0.5),
          sunken.withValues(alpha: 0.3),
        ],
      ),
      borderRadius: BorderRadius.circular(BrandRadius.md),
      border: Border.all(
        color: line.withValues(alpha: 0.5),
        width: 1,
      ),
    );
  }
}

// ============================================================================
// 🌈 GRADIENT PRESETS
// ============================================================================

class BrandGradients {
  BrandGradients._();

  /// Brand gradient (Cyan)
  static LinearGradient brand = const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      BrandColors.primary,
      BrandColors.primaryDark,
    ],
  );

  /// Success gradient
  static LinearGradient success = LinearGradient(
    colors: [
      BrandColors.success,
      BrandColors.success.withValues(alpha: 0.8),
    ],
  );

  /// Danger gradient
  static LinearGradient danger = LinearGradient(
    colors: [
      BrandColors.danger,
      BrandColors.danger.withValues(alpha: 0.8),
    ],
  );

  /// Glassmorphism effect
  static LinearGradient glass(Color baseColor) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          baseColor.withValues(alpha: 0.5),
          baseColor.withValues(alpha: 0.2),
        ],
      );
}
