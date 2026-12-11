import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Editorial Library design tokens (see docs/design/design-system.md).
/// Use these tokens (or the [AppColorsX] lookups) instead of raw hex values.
class AppColors {
  AppColors._();

  // Primary: forest green. 11.7:1 with white on top.
  static const Color primary = Color(0xFF193F2D);
  static const Color primaryDark = Color(0xFF8FC2A5);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryDark = Color(0xFF0E1A13);

  /// surface-2: muted sage panels, selected chips, quick actions.
  static const Color primaryContainer = Color(0xFFDCE7DD);
  static const Color primaryContainerDark = Color(0xFF1F2822);

  /// Decorative only (icons, dividers). Not for body text.
  static const Color sage = Color(0xFF78917C);

  static const Color amber = Color(0xFFBD8B45); // stars (graphic use only)
  static const Color amberText = Color(0xFF8A5E1F);
  static const Color amberTextDark = Color(0xFFD9A85E);
  static const Color success = Color(0xFF2F7A4F);
  static const Color successDark = Color(0xFF7FD3A0);
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerDark = Color(0xFFFF8A80);
  static const Color oxblood = Color(0xFF7A2630);

  // Light
  static const Color bg = Color(0xFFF6F4ED); // warm ivory
  static const Color surface = Color(0xFFFFFFFF);
  static const Color sunken = Color(0x0F202820); // tracks, disabled fills
  static const Color ink = Color(0xFF202820);
  static const Color muted = Color(0xFF5E665E);
  static const Color faint = Color(0xFF8D948D); // disabled, decorative
  static const Color separator = Color(0x1F202820);

  // Dark: deep green-charcoal, lighter surfaces instead of shadows.
  static const Color bgDark = Color(0xFF0F1411);
  static const Color surfaceDark = Color(0xFF171D19);
  static const Color elevatedDark = Color(0xFF1F2822);
  static const Color sunkenDark = Color(0x1FECEFE9);
  static const Color inkDark = Color(0xFFECEFE9);
  static const Color mutedDark = Color(0xFFA3ACA4);
  static const Color faintDark = Color(0xFF6E776F);
  static const Color separatorDark = Color(0x1FECEFE9);
}

/// Spacing scale (4 pt grid), radii and screen margin.
class AppSpace {
  AppSpace._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double x2 = 24;
  static const double x3 = 32;
  static const double x4 = 40;
  static const double x5 = 56;

  /// Mobile screen margin.
  static const double margin = 20;

  /// Gap between page sections.
  static const double section = 32;
}

class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  /// Book covers are paper, not app tiles.
  static const double cover = 6;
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

  /// Elevation of cards. Light only; dark mode uses lighter surfaces.
  List<BoxShadow> get cardShadow => isDark
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0F193F2D),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x14193F2D),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ];
}

/// Serif family: editorial titles and generated covers.
const String kSerif = 'Fraunces';

/// Sans family: all interface text.
const String kSans = 'InstrumentSans';

/// Numbers that line up in columns (counts, dates, stock).
const List<FontFeature> kTabular = [FontFeature.tabularFigures()];

/// Interface text style (Instrument Sans).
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

/// Editorial text style (Fraunces, variable font, high optical size).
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
  fontVariations: const [FontVariation('opsz', 72)],
);

/// Type scale from the design system. Pass [color] or let the widget tree
/// supply it through `DefaultTextStyle`/`context.label`.
class AppText {
  AppText._();

  /// Display (home hero title): Fraunces 30/36.
  static TextStyle display({Color? color}) =>
      serifStyle(30, height: 36 / 30, color: color);

  /// Title 1 (screen title): Fraunces 28/34.
  static TextStyle title1({Color? color}) =>
      serifStyle(28, height: 34 / 28, color: color);

  /// Title 2 (section title): Fraunces 21/26.
  static TextStyle title2({Color? color}) =>
      serifStyle(21, height: 26 / 21, color: color);

  /// Title 3 (card title): Instrument Sans 17/22.
  static TextStyle title3({Color? color}) =>
      sansStyle(17, height: 22 / 17, color: color);

  /// Body: 15/22.
  static TextStyle body({Color? color}) =>
      sansStyle(15, weight: FontWeight.w400, height: 22 / 15, color: color);

  /// Callout: 14/20.
  static TextStyle callout({Color? color}) =>
      sansStyle(14, weight: FontWeight.w500, height: 20 / 14, color: color);

  /// Label (buttons, chips): 14/18.
  static TextStyle label({Color? color}) =>
      sansStyle(14, height: 18 / 14, color: color);

  /// Caption: 12/16.
  static TextStyle caption({Color? color}) =>
      sansStyle(12, weight: FontWeight.w500, height: 16 / 12, color: color);

  /// Overline: 11/14, +0.08em, set uppercase by the caller.
  static TextStyle overline({Color? color}) =>
      sansStyle(11, height: 14 / 11, letterSpacing: 11 * 0.08, color: color);
}

/// Rounded corners helper kept for older call sites.
RoundedSuperellipseBorder squircle(double radius) =>
    RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(radius));

class AppTheme {
  AppTheme._();

  /// Kept for older call sites.
  static const Color primaryColor = AppColors.primary;

  static TextTheme _textTheme(Color ink, Color muted) => TextTheme(
    displayLarge: AppText.display(color: ink),
    displayMedium: AppText.display(color: ink),
    displaySmall: AppText.title1(color: ink),
    headlineLarge: AppText.title1(color: ink),
    headlineMedium: AppText.title2(color: ink),
    headlineSmall: AppText.title3(color: ink),
    titleLarge: AppText.title3(color: ink),
    titleMedium: sansStyle(15, color: ink, height: 20 / 15),
    titleSmall: AppText.label(color: ink),
    bodyLarge: AppText.body(color: ink),
    bodyMedium: AppText.body(color: ink),
    bodySmall: AppText.callout(color: muted),
    labelLarge: AppText.label(color: ink),
    labelMedium: AppText.caption(color: muted),
    labelSmall: AppText.caption(color: muted),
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
          borderRadius: BorderRadius.circular(AppRadius.md),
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
        barBackgroundColor: bg,
        textTheme: CupertinoTextThemeData(
          primaryColor: primary,
          textStyle: TextStyle(fontFamily: kSans, fontSize: 16, color: ink),
          actionTextStyle: TextStyle(
            fontFamily: kSans,
            fontSize: 17,
            color: primary,
          ),
          navTitleTextStyle: sansStyle(17, color: ink),
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        iconTheme: IconThemeData(color: ink),
        actionsIconTheme: IconThemeData(color: ink),
        titleTextStyle: sansStyle(17, color: ink),
      ),
      iconTheme: IconThemeData(color: primary),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(CupertinoIcons.back, size: 26),
        closeButtonIconBuilder: (_) => const Icon(CupertinoIcons.xmark),
      ),
      dividerTheme: DividerThemeData(color: separator, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: surface,
        shape: squircle(AppRadius.lg),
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
          textStyle: sansStyle(16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(44, 44),
          textStyle: sansStyle(15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: TextStyle(color: muted, fontSize: 15),
        labelStyle: TextStyle(color: muted, fontSize: 15),
        floatingLabelStyle: TextStyle(color: muted, fontSize: 13),
        prefixIconColor: muted,
        suffixIconColor: muted,
        border: fieldBorder(separator),
        enabledBorder: fieldBorder(separator),
        focusedBorder: fieldBorder(primary, 1.5),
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
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark ? AppColors.elevatedDark : surface,
        surfaceTintColor: Colors.transparent,
        shape: squircle(AppRadius.xl),
      ),
    );
  }

  static final ThemeData lightTheme = _build(dark: false);
  static final ThemeData darkTheme = _build(dark: true);
}
