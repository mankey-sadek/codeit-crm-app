import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// code it design tokens (from code-it-assets/css/tokens.css). Dark is the default.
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
  final Color success, successSoft, attn, attnSoft, info, infoSoft, danger, dangerSoft, warning, warningSoft;
  final bool dark;

  static const darkTokens = Ci(
    bg: Color(0xFF0B1120),           // Navy Deep - خلفية عميقة فاخرة
    surface: Color(0xFF131B2E),      // Surface elevated - سطح مرتفع
    sunken: Color(0xFF080D16),       // Sunken depth - عمق غاطس
    raised: Color(0xFF1A2538),       // Raised layer - طبقة مرفوعة
    line: Color(0xFF2D3E5C),         // Subtle border - بوردر ناعم
    control: Color(0xFF4A6BA5),      // Control element - عنصر تحكم
    ink: Color(0xFFF8FAFC),          // Pure white text - نص أبيض نقي
    muted: Color(0xFFCBD5E1),        // Muted text - نص خافت
    subtle: Color(0xFF94A3B8),       // Subtle text - نص دقيق
    brand: Color(0xFF06B6D4),        // Cyan Brand - أزرق سيان مميز
    brandSoft: Color(0xFF0A1F28),    // Brand background - خلفية العلامة
    onBrand: Color(0xFFFFFFFF),      // On brand text - نص على العلامة
    teal: Color(0xFF14B8A6),         // Teal accent - لمسة تركواز
    success: Color(0xFF10B981),      // Success green - أخضر النجاح
    successSoft: Color(0xFF0A2E1E),  // Success background
    attn: Color(0xFFF59E0B),         // Attention amber - كهرماني للانتباه
    attnSoft: Color(0xFF2E1F0A),     // Attention background
    info: Color(0xFF3B82F6),         // Info blue - أزرق معلوماتي
    infoSoft: Color(0xFF0A1A2E),     // Info background
    danger: Color(0xFFEF4444),       // Danger red - أحمر التنبيه
    dangerSoft: Color(0xFF2E0A0F),   // Danger background
    warning: Color(0xFFFBBF24),      // Warning yellow - أصفر التحذير
    warningSoft: Color(0xFF2E250A),  // Warning background
    dark: true,
  );

  static const lightTokens = Ci(
    bg: Color(0xFFF1F5F9),           // Slate background - خلفية سليت فاخرة
    surface: Color(0xFFFFFFFF),      // Pure white - أبيض نقي
    sunken: Color(0xFFF8FAFC),       // Soft sunken - غاطس ناعم
    raised: Color(0xFFFFFFFF),       // Elevated white - أبيض مرتفع
    line: Color(0xFFE2E8F0),         // Soft border - بوردر ناعم
    control: Color(0xFF64748B),      // Control gray - رمادي تحكم
    ink: Color(0xFF0F172A),          // Deep ink - حبر عميق
    muted: Color(0xFF475569),        // Muted slate - سليت خافت
    subtle: Color(0xFF94A3B8),       // Subtle gray - رمادي دقيق
    brand: Color(0xFF06B6D4),        // Cyan brand - سيان مميز
    brandSoft: Color(0xFFECFEFF),    // Soft cyan bg - خلفية سيان ناعمة
    onBrand: Color(0xFFFFFFFF),      // White on brand - أبيض على العلامة
    teal: Color(0xFF14B8A6),         // Teal accent - تركواز
    success: Color(0xFF10B981),      // Emerald success - زمردي للنجاح
    successSoft: Color(0xFFECFDF5),  // Soft green bg - خلفية خضراء ناعمة
    attn: Color(0xFFF59E0B),         // Amber attention - كهرماني
    attnSoft: Color(0xFFFEF3C7),     // Soft amber bg - خلفية كهرمانية ناعمة
    info: Color(0xFF3B82F6),         // Blue info - أزرق معلوماتي
    infoSoft: Color(0xFFEFF6FF),     // Soft blue bg - خلفية زرقاء ناعمة
    danger: Color(0xFFEF4444),       // Red danger - أحمر تنبيه
    dangerSoft: Color(0xFFFEF2F2),   // Soft red bg - خلفية حمراء ناعمة
    warning: Color(0xFFFBBF24),      // Yellow warning - أصفر تحذير
    warningSoft: Color(0xFFFEFCE8),  // Soft yellow bg - خلفية صفراء ناعمة
    dark: false,
  );

  @override
  Ci copyWith() => this;

  @override
  Ci lerp(ThemeExtension<Ci>? other, double t) => (other is Ci && t > .5) ? other : this;
}

extension CiX on BuildContext {
  Ci get ci => Theme.of(this).extension<Ci>()!;
  TextTheme get tt => Theme.of(this).textTheme;
}

const kFont = 'Readex';
const kMono = 'FiraCode';
const kDisplay = 'Poppins';

ThemeData buildTheme(Ci c) {
  final base = c.dark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);
  
  // Typography Scale - مقياس تايبوغرافي احترافي
  TextStyle s(double size, FontWeight w, Color col, {double h = 1.5, double? ls}) =>
      TextStyle(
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
      systemOverlayStyle: c.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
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
      shadowColor: c.dark ? Colors.black.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.05),
      elevation: c.dark ? 2 : 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.sunken,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: text.bodyMedium!.copyWith(color: c.subtle),
      labelStyle: text.bodySmall!.copyWith(color: c.muted, fontWeight: FontWeight.w500),
      floatingLabelStyle: text.bodySmall!.copyWith(color: c.brand, fontWeight: FontWeight.w600),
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
        textStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.1),
        elevation: c.dark ? 2 : 1,
        shadowColor: c.dark ? Colors.black.withValues(alpha: 0.3) : c.brand.withValues(alpha: 0.2),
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
        textStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.1),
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
          if (s.contains(WidgetState.disabled)) return c.line.withValues(alpha: 0.1);
          return c.sunken;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return c.brand;
          if (s.contains(WidgetState.disabled)) return c.subtle;
          return c.muted;
        }),
        side: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return BorderSide(color: c.brand, width: 1.5);
          return BorderSide(color: c.line, width: 1);
        }),
        textStyle: WidgetStatePropertyAll(text.labelMedium!.copyWith(fontWeight: FontWeight.w600)),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        padding: WidgetStatePropertyAll(const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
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
      secondaryLabelStyle: text.labelMedium!.copyWith(fontWeight: FontWeight.w500),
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
      unselectedLabelStyle: text.titleSmall!.copyWith(fontWeight: FontWeight.w500),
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
        if (s.contains(WidgetState.disabled)) return c.line.withValues(alpha: 0.3);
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
