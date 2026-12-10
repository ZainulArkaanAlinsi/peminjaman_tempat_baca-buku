import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// iOS system colours (grouped background, white cells, hairline separators)
/// with the brand forest green as the single tint. Use these tokens (or the [AppColorsX] lookups) instead of raw
/// hex values in widgets.
class AppColors {
  AppColors._();

  // Accent. Forest green is 7.1:1 on ivory, so it is safe for small text.
  static const Color primary = Color(0xFF2F5D46);
  static const Color primaryDark = Color(0xFF86BF9F);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryDark = Color(0xFF0E1A13);
  static const Color primaryContainer = Color(0xFFDCE8E0);
  static const Color primaryContainerDark = Color(0xFF243A2E);

  static const Color amber = Color(0xFFB7791F); // stars (graphic use only)
  static const Color amberText = Color(0xFF86550F);
  static const Color amberTextDark = Color(0xFFE0A850);
  static const Color success = Color(0xFF2F7A4F);
  static const Color successDark = Color(0xFF7FD3A0);
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerDark = Color(0xFFFF8A80);
  static const Color oxblood = Color(0xFF7A2630);

  // Light
  static const Color bg = Color(0xFFF2F2F7); // iOS systemGroupedBackground
  static const Color surface = Color(0xFFFFFFFF);
  static const Color sunken = Color(0x1F767680); // search fields, tracks
  static const Color ink = Color(0xFF000000);
  static const Color muted = Color(0x993C3C43); // iOS secondaryLabel
  static const Color faint = Color(0x4D3C3C43); // tertiary, placeholder only
  static const Color separator = Color(0x4A3C3C43); // iOS separator

  // Dark: warm deep green-charcoal, never pure black.
  static const Color bgDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF1C1C1E);
  static const Color elevatedDark = Color(0xFF2C2C2E);
  static const Color sunkenDark = Color(0x3D767680);
  static const Color inkDark = Color(0xFFFFFFFF);
  static const Color mutedDark = Color(0x99EBEBF5);
  static const Color faintDark = Color(0x4DEBEBF5);
  static const Color separatorDark = Color(0x99545458);
}

/// Brightness-aware lookups so widgets stay correct in light and dark mode.
extension AppColorsX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get groupedBg => isDark ? AppColors.bgDark : AppColors.bg;
  Color get surface => isDark ? AppColors.surfaceDark : AppColors.surface;
  Color get elevated => isDark ? AppColors.elevatedDark : AppColors.surface;
  Color get sunken => isDark ? AppColors.sunkenDark : AppColors.sunken;
  Color get label => isDark ? AppColors.inkDark : AppColors.ink;
  Color get labelSecondary => isDark ? AppColors.mutedDark : AppColors.muted;
  Color get labelTertiary => isDark ? AppColors.faintDark : AppColors.faint;
  Color get separator => isDark ? AppColors.separatorDark : AppColors.separator;
  Color get fill => sunken;
  Color get tint => isDark ? AppColors.primaryDark : AppColors.primary;
  Color get onTint => isDark ? AppColors.onPrimaryDark : AppColors.onPrimary;
  Color get tintContainer =>
      isDark ? AppColors.primaryContainerDark : AppColors.primaryContainer;
  Color get destructive => isDark ? AppColors.dangerDark : AppColors.danger;
  Color get successText => isDark ? AppColors.successDark : AppColors.success;
  Color get warningText =>
      isDark ? AppColors.amberTextDark : AppColors.amberText;
}

/// Serif family: only used inside generated book covers.
const String kSerif = 'Fraunces';

/// Sans body family.
const String kSans = 'InstrumentSans';

/// Numbers that line up in columns (counts, dates, stock).
const List<FontFeature> kTabular = [FontFeature.tabularFigures()];

/// UI title style: bold sans, iOS-like.
TextStyle sansStyle(
  double size, {
  FontWeight weight = FontWeight.w600,
  Color? color,
  double height = 1.2,
  double? letterSpacing,
}) => TextStyle(
  fontFamily: kSans,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
);

/// Serif style for generated covers. Fraunces is a variable font.
TextStyle serifStyle(
  double size, {
  FontWeight weight = FontWeight.w600,
  Color? color,
  double height = 1.15,
  double? letterSpacing,
}) => TextStyle(
  fontFamily: kSerif,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
);

/// Continuous-ish rounded corners. Kept as a helper for older call sites.
RoundedSuperellipseBorder squircle(double radius) =>
    RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(radius));

class AppTheme {
  AppTheme._();

  /// Kept for older call sites.
  static const Color primaryColor = AppColors.primary;

  static TextTheme _textTheme(Color ink, Color muted) => TextTheme(
    displayLarge: sansStyle(34, weight: FontWeight.w700, color: ink),
    displayMedium: sansStyle(34, weight: FontWeight.w700, color: ink),
    displaySmall: sansStyle(28, weight: FontWeight.w700, color: ink),
    headlineLarge: sansStyle(28, weight: FontWeight.w700, color: ink),
    headlineMedium: sansStyle(22, weight: FontWeight.w700, color: ink),
    headlineSmall: sansStyle(20, weight: FontWeight.w600, color: ink),
    titleLarge: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
    titleSmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
    bodyLarge: TextStyle(fontSize: 16, color: ink, height: 1.4),
    bodyMedium: TextStyle(fontSize: 15, color: ink, height: 1.4),
    bodySmall: TextStyle(fontSize: 13, color: muted, height: 1.35),
    labelLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
    labelMedium: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: muted,
    ),
    labelSmall: TextStyle(fontSize: 12, color: muted),
  );

  static const _transitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
    },
  );

  static ThemeData _build({required bool dark}) {
    final bg = dark ? AppColors.bgDark : AppColors.bg;
    final surface = dark ? AppColors.surfaceDark : AppColors.surface;
    final ink = dark ? AppColors.inkDark : AppColors.ink;
    final muted = dark ? AppColors.mutedDark : AppColors.muted;
    final faint = dark ? AppColors.faintDark : AppColors.faint;
    final separator = dark ? AppColors.separatorDark : AppColors.separator;
    final sunken = dark ? AppColors.sunkenDark : AppColors.sunken;
    final primary = dark ? AppColors.primaryDark : AppColors.primary;
    final onPrimary = dark ? AppColors.onPrimaryDark : AppColors.onPrimary;
    final container = dark
        ? AppColors.primaryContainerDark
        : AppColors.primaryContainer;
    final danger = dark ? AppColors.dangerDark : AppColors.danger;
    final text = _textTheme(ink, muted);

    OutlineInputBorder fieldBorder(Color c, [double w = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: w == 0 ? BorderSide.none : BorderSide(color: c, width: w),
        );

    return ThemeData(
      useMaterial3: true,
      fontFamily: kSans,
      brightness: dark ? Brightness.dark : Brightness.light,
      platform: TargetPlatform.iOS,
      splashFactory: NoSplash.splashFactory,
      highlightColor: sunken,
      colorScheme: ColorScheme(
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: container,
        onPrimaryContainer: dark ? AppColors.primaryDark : AppColors.primary,
        secondary: primary,
        onSecondary: onPrimary,
        secondaryContainer: container,
        onSecondaryContainer: ink,
        surface: surface,
        onSurface: ink,
        onSurfaceVariant: muted,
        surfaceContainerHighest: sunken,
        outline: muted,
        outlineVariant: separator,
        error: danger,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      textTheme: text,
      primaryTextTheme: text,
      pageTransitionsTheme: _transitions,
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
        primaryColor: primary,
        scaffoldBackgroundColor: bg,
        barBackgroundColor: dark
            ? const Color(0xBD1D1D1F)
            : const Color(0xC7F9F9F9),
        textTheme: CupertinoTextThemeData(
          primaryColor: primary,
          textStyle: TextStyle(fontFamily: kSans, fontSize: 16, color: ink),
          actionTextStyle: TextStyle(
            fontFamily: kSans,
            fontSize: 17,
            color: primary,
          ),
          navLargeTitleTextStyle: sansStyle(
            34,
            weight: FontWeight.w700,
            color: ink,
            letterSpacing: 0.3,
          ),
          navTitleTextStyle: sansStyle(17, color: ink),
          tabLabelTextStyle: TextStyle(
            fontFamily: kSans,
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: muted,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        iconTheme: IconThemeData(color: primary),
        actionsIconTheme: IconThemeData(color: primary),
        titleTextStyle: sansStyle(17, color: ink),
      ),
      iconTheme: IconThemeData(color: primary),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(CupertinoIcons.back, size: 28),
        closeButtonIconBuilder: (_) => const Icon(CupertinoIcons.xmark),
      ),
      dividerTheme: DividerThemeData(color: separator, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: surface,
        shape: squircle(12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          disabledBackgroundColor: sunken,
          disabledForegroundColor: faint,
          elevation: 0,
          minimumSize: const Size(44, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: squircle(14),
          textStyle: const TextStyle(
            fontFamily: kSans,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(44, 44),
          textStyle: const TextStyle(
            fontFamily: kSans,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: sunken,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: TextStyle(color: faint, fontSize: 16),
        labelStyle: TextStyle(color: muted, fontSize: 16),
        floatingLabelStyle: TextStyle(color: muted, fontSize: 13),
        prefixIconColor: muted,
        suffixIconColor: muted,
        border: fieldBorder(Colors.transparent, 0),
        enabledBorder: fieldBorder(Colors.transparent, 0),
        focusedBorder: fieldBorder(primary, 1),
        errorBorder: fieldBorder(danger),
        focusedErrorBorder: fieldBorder(danger, 1.5),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionHandleColor: primary,
        selectionColor: primary.withValues(alpha: 0.25),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: sunken,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? AppColors.elevatedDark : surface,
        showDragHandle: true,
        dragHandleColor: faint,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }

  static final ThemeData lightTheme = _build(dark: false);
  static final ThemeData darkTheme = _build(dark: true);
}
