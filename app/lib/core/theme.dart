import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// **ze space CRM design system**
///
/// ze space tokens (Figma "ze space": navy surfaces, cyan brand in dark, navy brand in light)
/// 
/// **Design Principles:**
/// - WCAG AA accessibility compliance (minimum 4.5:1 contrast)
/// - Consistent visual hierarchy across light & dark ocean themes
/// 
/// **Color Architecture:**
/// - **Surfaces**: Ocean depth layers (dark navy → deep blue → medium blue)
/// - **Typography**: Blue-toned hierarchy (navy ink → blue-gray muted → light blue subtle)
/// - **Brand**: cyan #3FE0FF on dark, navy #054568 on light
/// - **Semantic**: 5-state system (success, info, attention, warning, danger)
///
/// **Usage:**
/// ```dart
/// // Access colors via context extension
/// final brandColor = context.ci.brand;
/// final textColor = context.ci.ink;
///
/// // Typography
/// final heading = context.tt.headlineSmall;
/// ```
@immutable
class Ci extends ThemeExtension<Ci> {
  const Ci({
    required this.bg,
    required this.surface,
    required this.sunken,
    required this.raised,
    required this.line,
    required this.control,
    required this.ink,
    required this.muted,
    required this.subtle,
    required this.brand,
    required this.brandSoft,
    required this.onBrand,
    required this.teal,
    required this.success,
    required this.successSoft,
    required this.attn,
    required this.attnSoft,
    required this.info,
    required this.infoSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.warningSoft,
    required this.dark,
  });

  final Color bg, surface, sunken, raised, line, control, ink, muted, subtle;
  final Color brand, brandSoft, onBrand, teal;
  final Color success,
      successSoft,
      attn,
      attnSoft,
      info,
      infoSoft,
      danger,
      dangerSoft,
      warning,
      warningSoft;
  final bool dark;

  /// Dark Theme - Ocean Depth Professional
  /// Sophisticated navy palette inspired by enterprise dashboards
  /// Refined blue tones for extended professional use
  static const darkTokens = Ci(
    bg: Color(0xFF02151F),
    surface: Color(0xFF072B43),
    sunken: Color(0xFF041C2B),
    raised: Color(0xFF0A3A58),
    line: Color(0xFF134B6E),
    control: Color(0xFF5692AA),
    ink: Color(0xFFEAF0F3),
    muted: Color(0xFFA6B1B8),
    subtle: Color(0xFF96A2AA),
    brand: Color(0xFF3FE0FF),
    brandSoft: Color(0xFF0A3A58),
    onBrand: Color(0xFF04202E),
    teal: Color(0xFF5692AA),
    success: Color(0xFF4ADE80),
    successSoft: Color(0xFF0E2A1B),
    attn: Color(0xFFFF9F45),
    attnSoft: Color(0xFF3A230C),
    info: Color(0xFF6CB8FF),
    infoSoft: Color(0xFF10263D),
    danger: Color(0xFFFF5C6C),
    dangerSoft: Color(0xFF3A1218),
    warning: Color(0xFFFFC857),
    warningSoft: Color(0xFF33290A),
    dark: true,
  );

  /// Light Theme - Ocean Breeze Professional
  /// Clean, airy design with sophisticated blue-gray palette
  /// WCAG AA compliant with professional enterprise aesthetics
  static const lightTokens = Ci(
    bg: Color(0xFFF6F7F8),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFEEF0F2),
    raised: Color(0xFFFFFFFF),
    line: Color(0xFFDCE0E3),
    control: Color(0xFFAAB3B8),
    ink: Color(0xFF072B43),
    muted: Color(0xFF464E53),
    subtle: Color(0xFF626B70),
    brand: Color(0xFF054568),
    brandSoft: Color(0xFFE6EEF3),
    onBrand: Color(0xFFFFFFFF),
    teal: Color(0xFF0096C7),
    success: Color(0xFF15803D),
    successSoft: Color(0xFFDCFCE7),
    attn: Color(0xFFB04A00),
    attnSoft: Color(0xFFFDEEDF),
    info: Color(0xFF1E63B8),
    infoSoft: Color(0xFFE3EEFB),
    danger: Color(0xFFC0262D),
    dangerSoft: Color(0xFFFDE8EA),
    warning: Color(0xFF8A5A00),
    warningSoft: Color(0xFFFFF3D6),
    dark: false,
  );

  @override
  Ci copyWith() => this;

  @override
  Ci lerp(ThemeExtension<Ci>? other, double t) =>
      (other is Ci && t > .5) ? other : this;
}

extension CiX on BuildContext {
  Ci get ci => Theme.of(this).extension<Ci>()!;
  TextTheme get tt => Theme.of(this).textTheme;
}

const kFont = 'Tajawal';
const kMono = 'FiraCode';
const kDisplay = 'Tajawal';

ThemeData buildTheme(Ci c) {
  final base = c.dark
      ? ThemeData.dark(useMaterial3: true)
      : ThemeData.light(useMaterial3: true);

  // Typography Scale - مقياس تايبوغرافي احترافي
  TextStyle s(
    double size,
    FontWeight w,
    Color col, {
    double h = 1.5,
    double? ls,
  }) => TextStyle(
    fontFamily: kFont,
    fontSize: size,
    fontWeight: w,
    color: col,
    height: h,
    letterSpacing: ls ?? (w.value >= FontWeight.w600.value ? -0.02 : 0),
  );

  final text = TextTheme(
    displaySmall: s(32, FontWeight.w700, c.ink, h: 1.2, ls: -0.5),
    headlineSmall: s(24, FontWeight.w700, c.ink, h: 1.3, ls: -0.3),
    titleLarge: s(20, FontWeight.w600, c.ink, h: 1.4),
    titleMedium: s(16, FontWeight.w600, c.ink, h: 1.5),
    titleSmall: s(14, FontWeight.w600, c.ink, h: 1.5),
    bodyLarge: s(16, FontWeight.w400, c.ink, h: 1.6),
    bodyMedium: s(14, FontWeight.w400, c.ink, h: 1.6),
    bodySmall: s(13, FontWeight.w400, c.muted, h: 1.5),
    labelLarge: s(15, FontWeight.w600, c.ink, h: 1.4),
    labelMedium: s(13, FontWeight.w500, c.muted, h: 1.4),
    labelSmall: s(12, FontWeight.w500, c.subtle, h: 1.4),
  );
  final scheme = ColorScheme(
    brightness: c.dark ? Brightness.dark : Brightness.light,
    primary: c.brand,
    onPrimary: c.onBrand,
    secondary: c.teal,
    onSecondary: c.onBrand,
    secondaryContainer: c.brandSoft,
    onSecondaryContainer: c.brand,
    primaryContainer: c.brandSoft,
    onPrimaryContainer: c.brand,
    onSurfaceVariant: c.muted,
    error: c.danger,
    onError: Colors.white,
    surface: c.surface,
    onSurface: c.ink,
    surfaceContainerLowest: c.sunken,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.raised,
    surfaceContainerHighest: c.raised,
    outline: c.line,
    outlineVariant: c.line,
  );
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    textTheme: text,
    extensions: [c],
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(
      color: c.line,
      thickness: 1,
      space: 1,
      indent: 0,
      endIndent: 0,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.ink,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      titleSpacing: 16,
      toolbarHeight: 64,
      titleTextStyle: text.titleLarge!.copyWith(fontWeight: FontWeight.w600),
      iconTheme: IconThemeData(color: c.ink, size: 24),
      actionsIconTheme: IconThemeData(color: c.ink, size: 24),
      systemOverlayStyle: c.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: c.dark ? c.line.withValues(alpha: 0.4) : c.line,
          width: 1,
        ),
      ),
      shadowColor: c.dark
          ? Colors.black.withValues(alpha: 0.3)
          : Colors.black.withValues(alpha: 0.05),
      elevation: c.dark ? 2 : 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.sunken,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: text.bodyMedium!.copyWith(color: c.subtle),
      labelStyle: text.bodySmall!.copyWith(
        color: c.muted,
        fontWeight: FontWeight.w500,
      ),
      floatingLabelStyle: text.bodySmall!.copyWith(
        color: c.brand,
        fontWeight: FontWeight.w600,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.line, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.line, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.brand, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.danger, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c.danger, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.brand,
        foregroundColor: c.onBrand,
        disabledBackgroundColor: c.line,
        disabledForegroundColor: c.subtle,
        minimumSize: const Size(88, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: text.labelLarge!.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
        elevation: c.dark ? 2 : 1,
        shadowColor: c.dark
            ? Colors.black.withValues(alpha: 0.3)
            : c.brand.withValues(alpha: 0.2),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.ink,
        disabledForegroundColor: c.subtle,
        side: BorderSide(color: c.line, width: 1.5),
        minimumSize: const Size(88, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: text.labelLarge!.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.brand,
        disabledForegroundColor: c.subtle,
        minimumSize: const Size(64, 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return c.brandSoft;
          if (s.contains(WidgetState.disabled))
            return c.line.withValues(alpha: 0.1);
          return c.sunken;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return c.brand;
          if (s.contains(WidgetState.disabled)) return c.subtle;
          return c.muted;
        }),
        side: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected))
            return BorderSide(color: c.brand, width: 1.5);
          return BorderSide(color: c.line, width: 1);
        }),
        textStyle: WidgetStatePropertyAll(
          text.labelMedium!.copyWith(fontWeight: FontWeight.w600),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        padding: WidgetStatePropertyAll(
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.sunken,
      deleteIconColor: c.muted,
      disabledColor: c.line,
      selectedColor: c.brandSoft,
      secondarySelectedColor: c.brandSoft,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      side: BorderSide(color: c.line, width: 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: text.labelMedium!.copyWith(fontWeight: FontWeight.w500),
      secondaryLabelStyle: text.labelMedium!.copyWith(
        fontWeight: FontWeight.w500,
      ),
      iconTheme: IconThemeData(color: c.muted, size: 18),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: c.surface,
      showDragHandle: true,
      dragHandleColor: c.line,
      dragHandleSize: const Size(40, 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      elevation: c.dark ? 8 : 2,
      shadowColor: Colors.black.withValues(alpha: c.dark ? 0.3 : 0.1),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.raised,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.ink),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: c.dark ? 4 : 2,
      actionTextColor: c.brand,
      closeIconColor: c.muted,
      insetPadding: const EdgeInsets.all(16),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.brand,
      foregroundColor: c.onBrand,
      elevation: c.dark ? 4 : 2,
      focusElevation: c.dark ? 6 : 3,
      hoverElevation: c.dark ? 6 : 3,
      highlightElevation: c.dark ? 8 : 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      iconSize: 24,
      sizeConstraints: const BoxConstraints.tightFor(width: 56, height: 56),
      extendedSizeConstraints: const BoxConstraints.tightFor(height: 56),
      extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
      extendedTextStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w600),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: c.ink,
      unselectedLabelColor: c.subtle,
      labelStyle: text.titleSmall!.copyWith(fontWeight: FontWeight.w600),
      unselectedLabelStyle: text.titleSmall!.copyWith(
        fontWeight: FontWeight.w500,
      ),
      indicatorColor: c.brand,
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: c.line,
      dividerHeight: 1,
      tabAlignment: TabAlignment.start,
      labelPadding: const EdgeInsets.symmetric(horizontal: 16),
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: c.brand, width: 3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.muted,
      textColor: c.ink,
      tileColor: Colors.transparent,
      selectedTileColor: c.brandSoft,
      selectedColor: c.brand,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      minLeadingWidth: 40,
      minVerticalPadding: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titleTextStyle: text.titleSmall,
      subtitleTextStyle: text.bodySmall,
      leadingAndTrailingTextStyle: text.labelMedium,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return c.onBrand;
        if (s.contains(WidgetState.disabled)) return c.line;
        return c.surface;
      }),
      trackColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.selected)) return c.brand;
        if (s.contains(WidgetState.disabled))
          return c.line.withValues(alpha: 0.3);
        return c.line;
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.brand,
      linearTrackColor: c.line,
      circularTrackColor: c.line,
      linearMinHeight: 6,
      refreshBackgroundColor: c.surface,
    ),
  );
}
