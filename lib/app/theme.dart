import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// iOS semantic system colors (Apple HIG). Use these tokens instead of raw
/// hex values in widgets.
class AppColors {
  AppColors._();

  // Tint: systemIndigo. 5.6:1 on white, so it is safe for small text too.
  static const Color tint = Color(0xFF5856D6);
  static const Color tintDark = Color(0xFF5E5CE6);

  static const Color red = Color(0xFFFF3B30);
  static const Color redDark = Color(0xFFFF453A);
  static const Color redText = Color(0xFFD70015); // high-contrast variant
  static const Color orange = Color(0xFFFF9500);
  static const Color green = Color(0xFF34C759);
  static const Color blue = Color(0xFF007AFF);
  static const Color pink = Color(0xFFFF2D55);
  static const Color gray = Color(0xFF8E8E93);

  // Light
  static const Color groupedBg = Color(0xFFF2F2F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color tertiaryBg = Color(0xFFE5E5EA);
  static const Color label = Color(0xFF000000);
  static const Color labelSecondary = Color(0x993C3C43); // 60%
  static const Color labelTertiary = Color(0x4D3C3C43); // 30%, placeholder only
  static const Color separator = Color(0x2E3C3C43); // 18%
  static const Color fill = Color(0x1F767680); // 12%, search/text fields

  // Dark
  static const Color groupedBgDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF1C1C1E);
  static const Color elevatedDark = Color(0xFF2C2C2E);
  static const Color tertiaryBgDark = Color(0xFF3A3A3C);
  static const Color labelDark = Color(0xFFFFFFFF);
  static const Color labelSecondaryDark = Color(0x99EBEBF5);
  static const Color labelTertiaryDark = Color(0x4DEBEBF5);
  static const Color separatorDark = Color(0x5C545458);
  static const Color fillDark = Color(0x3D767680);
}

/// Brightness-aware lookups so widgets stay correct in light and dark mode.
extension AppColorsX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get groupedBg => isDark ? AppColors.groupedBgDark : AppColors.groupedBg;
  Color get surface => isDark ? AppColors.surfaceDark : AppColors.surface;
  Color get label => isDark ? AppColors.labelDark : AppColors.label;
  Color get labelSecondary =>
      isDark ? AppColors.labelSecondaryDark : AppColors.labelSecondary;
  Color get labelTertiary =>
      isDark ? AppColors.labelTertiaryDark : AppColors.labelTertiary;
  Color get separator => isDark ? AppColors.separatorDark : AppColors.separator;
  Color get fill => isDark ? AppColors.fillDark : AppColors.fill;
  Color get tint => isDark ? AppColors.tintDark : AppColors.tint;
  Color get destructive => isDark ? AppColors.redDark : AppColors.redText;
  Color get successText => isDark ? AppColors.green : const Color(0xFF248A3D);
  Color get warningText => isDark ? AppColors.orange : const Color(0xFFB25000);
}

/// Continuous (squircle) corners, as on iOS.
RoundedSuperellipseBorder squircle(double radius) =>
    RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(radius));

class AppTheme {
  AppTheme._();

  /// Kept for older call sites.
  static const Color primaryColor = AppColors.tint;

  // HIG text styles. The platform font is used (SF Pro on Apple devices).
  static TextTheme _textTheme(Color label, Color secondary) => TextTheme(
    displayLarge: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      color: label,
      height: 1.2,
    ),
    displayMedium: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      color: label,
      height: 1.2,
    ),
    displaySmall: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: label,
      height: 1.2,
    ),
    headlineLarge: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: label,
    ),
    headlineMedium: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: label,
    ),
    headlineSmall: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: label,
    ),
    titleLarge: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: label,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: label,
    ),
    titleSmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: label,
    ),
    bodyLarge: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w400,
      color: label,
      height: 1.3,
    ),
    bodyMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: label,
      height: 1.35,
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: secondary,
    ),
    labelLarge: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: label,
    ),
    labelMedium: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: secondary,
    ),
    labelSmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: secondary,
    ),
  );

  static const _cupertinoTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
    },
  );

  static ThemeData _build({required bool dark}) {
    final bg = dark ? AppColors.groupedBgDark : AppColors.groupedBg;
    final surface = dark ? AppColors.surfaceDark : AppColors.surface;
    final label = dark ? AppColors.labelDark : AppColors.label;
    final secondary = dark
        ? AppColors.labelSecondaryDark
        : AppColors.labelSecondary;
    final tertiary = dark
        ? AppColors.labelTertiaryDark
        : AppColors.labelTertiary;
    final separator = dark ? AppColors.separatorDark : AppColors.separator;
    final fill = dark ? AppColors.fillDark : AppColors.fill;
    final tint = dark ? AppColors.tintDark : AppColors.tint;
    final red = dark ? AppColors.redDark : AppColors.red;
    final text = _textTheme(label, secondary);

    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      platform: TargetPlatform.iOS,
      splashFactory: NoSplash.splashFactory,
      highlightColor: fill,
      colorScheme: (dark ? const ColorScheme.dark() : const ColorScheme.light())
          .copyWith(
            primary: tint,
            onPrimary: Colors.white,
            secondary: tint,
            surface: surface,
            onSurface: label,
            outline: secondary,
            outlineVariant: separator,
            error: red,
          ),
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      textTheme: text,
      pageTransitionsTheme: _cupertinoTransitions,
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
        primaryColor: tint,
        scaffoldBackgroundColor: bg,
        barBackgroundColor: (dark
            ? const Color(0xBD1D1D1F)
            : const Color(0xC7F9F9F9)),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: label,
        iconTheme: IconThemeData(color: tint),
        actionsIconTheme: IconThemeData(color: tint),
        titleTextStyle: text.titleLarge,
      ),
      iconTheme: IconThemeData(color: tint),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(CupertinoIcons.back, size: 28),
        closeButtonIconBuilder: (_) => const Icon(CupertinoIcons.xmark),
      ),
      dividerTheme: DividerThemeData(
        color: separator,
        thickness: 0.5,
        space: 0.5,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: surface,
        shape: squircle(12),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tint,
          foregroundColor: Colors.white,
          disabledBackgroundColor: fill,
          disabledForegroundColor: tertiary,
          elevation: 0,
          minimumSize: const Size(44, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: squircle(14),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tint,
          minimumSize: const Size(44, 44),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fill,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: TextStyle(color: tertiary, fontSize: 17),
        labelStyle: TextStyle(color: secondary, fontSize: 17),
        floatingLabelStyle: TextStyle(color: secondary, fontSize: 13),
        prefixIconColor: secondary,
        suffixIconColor: secondary,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: tint, width: 1),
        ),
        errorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: red)),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: red, width: 1),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: tint,
        selectionHandleColor: tint,
        selectionColor: tint.withValues(alpha: 0.25),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: tint,
        linearTrackColor: fill,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? AppColors.elevatedDark : surface,
        showDragHandle: true,
        dragHandleColor: tertiary,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
    );
  }

  static final ThemeData lightTheme = _build(dark: false);
  static final ThemeData darkTheme = _build(dark: true);
}
