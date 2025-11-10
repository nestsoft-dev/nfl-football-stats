import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

const _mediumCornerRadius = 20.0;

TextTheme _buildTextTheme(TextTheme base, {required bool isDark}) {
  final onColor = isDark ? AppColors.white : AppColors.charcoal;

  return base
      .copyWith(
        headlineLarge: base.headlineLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
        headlineMedium: base.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: base.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: base.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        bodyMedium: base.bodyMedium?.copyWith(height: 1.5),
        labelLarge: base.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      )
      .apply(displayColor: onColor, bodyColor: onColor);
}

final ColorScheme _lightColorScheme = ColorScheme.light(
  primary: AppColors.navy,
  onPrimary: AppColors.white,
  secondary: AppColors.red,
  onSecondary: AppColors.white,
  tertiary: AppColors.gold,
  onTertiary: AppColors.charcoal,
  surface: AppColors.white,
  onSurface: AppColors.charcoal,
  surfaceVariant: AppColors.lightNavy,
  onSurfaceVariant: AppColors.grey,
  background: AppColors.white,
  onBackground: AppColors.charcoal,
  error: AppColors.redAlert,
  onError: AppColors.white,
  outline: const Color(0xFFCBD2E0),
);

final ColorScheme _darkColorScheme = ColorScheme.dark(
  primary: AppColors.gold,
  onPrimary: AppColors.charcoal,
  secondary: AppColors.red,
  onSecondary: AppColors.white,
  tertiary: AppColors.navy,
  onTertiary: AppColors.white,
  surface: AppColors.charcoal,
  onSurface: AppColors.white,
  surfaceVariant: const Color(0xFF2F2F2F),
  onSurfaceVariant: const Color(0xFF9CA3AF),
  background: const Color(0xFF0F182B),
  onBackground: AppColors.white,
  error: AppColors.redAlert,
  onError: AppColors.white,
  outline: const Color(0xFF3B3B3B),
);

final TextTheme _lightTextTheme = _buildTextTheme(
  Typography.material2021().black,
  isDark: false,
);
final TextTheme _darkTextTheme = _buildTextTheme(
  Typography.material2021().white,
  isDark: true,
);

final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: _lightColorScheme,
  scaffoldBackgroundColor: AppColors.white,
  textTheme: _lightTextTheme,
  appBarTheme: const AppBarTheme(
    elevation: 0,
    backgroundColor: Colors.transparent,
    foregroundColor: AppColors.charcoal,
    centerTitle: true,
    systemOverlayStyle: SystemUiOverlayStyle.dark,
    titleTextStyle: TextStyle(
      color: AppColors.charcoal,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
  ),
  cardTheme: CardThemeData(
    color: AppColors.white,
    surfaceTintColor: AppColors.white,
    elevation: 2,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    shadowColor: Colors.black.withOpacity(0.05),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_mediumCornerRadius),
    ),
  ),
  dividerTheme: DividerThemeData(
    thickness: 1,
    space: 32,
    color: _lightColorScheme.outline.withOpacity(0.5),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: AppColors.lightNavy,
    selectedColor: AppColors.navy,
    labelStyle: _lightTextTheme.labelLarge!,
    secondaryLabelStyle: _lightTextTheme.labelLarge!,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    shape: const StadiumBorder(),
  ),
  listTileTheme: ListTileThemeData(
    tileColor: _lightColorScheme.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _lightColorScheme.surfaceVariant,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: _lightColorScheme.primary, width: 1.4),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: AppColors.red,
    foregroundColor: AppColors.white,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.navy,
      foregroundColor: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: _lightTextTheme.labelLarge,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.navy,
      foregroundColor: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: _lightTextTheme.labelLarge,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.navy,
      side: BorderSide(color: _lightColorScheme.outline),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: _lightTextTheme.labelLarge,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.navy,
      textStyle: _lightTextTheme.labelLarge,
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: AppColors.white,
    indicatorColor: AppColors.navy.withOpacity(0.12),
    labelTextStyle: MaterialStateProperty.all(_lightTextTheme.labelMedium),
  ),
  scrollbarTheme: ScrollbarThemeData(
    thumbColor: MaterialStateProperty.all(AppColors.navy.withOpacity(0.3)),
    thickness: MaterialStateProperty.all(6),
    radius: const Radius.circular(16),
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: AppColors.white,
    surfaceTintColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    showDragHandle: true,
  ),
);

final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: _darkColorScheme,
  scaffoldBackgroundColor: _darkColorScheme.background,
  textTheme: _darkTextTheme,
  appBarTheme: const AppBarTheme(
    elevation: 0,
    backgroundColor: Colors.transparent,
    foregroundColor: AppColors.white,
    centerTitle: true,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    titleTextStyle: TextStyle(
      color: AppColors.white,
      fontSize: 18,
      fontWeight: FontWeight.w700,
    ),
  ),
  cardTheme: CardThemeData(
    color: _darkColorScheme.surface,
    surfaceTintColor: _darkColorScheme.surface,
    elevation: 2,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    shadowColor: Colors.black.withOpacity(0.2),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_mediumCornerRadius),
    ),
  ),
  dividerTheme: DividerThemeData(
    thickness: 1,
    space: 32,
    color: _darkColorScheme.outline.withOpacity(0.4),
  ),
  chipTheme: ChipThemeData(
    backgroundColor: _darkColorScheme.surfaceVariant,
    selectedColor: AppColors.gold,
    labelStyle: _darkTextTheme.labelLarge!,
    secondaryLabelStyle: _darkTextTheme.labelLarge!,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    shape: const StadiumBorder(),
  ),
  listTileTheme: ListTileThemeData(
    tileColor: _darkColorScheme.surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _darkColorScheme.surfaceVariant,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: _darkColorScheme.primary, width: 1.4),
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: AppColors.gold,
    foregroundColor: AppColors.charcoal,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.charcoal,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: _darkTextTheme.labelLarge,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.charcoal,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: _darkTextTheme.labelLarge,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.gold,
      side: BorderSide(color: _darkColorScheme.outline),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: _darkTextTheme.labelLarge,
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.gold,
      textStyle: _darkTextTheme.labelLarge,
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: _darkColorScheme.surface,
    indicatorColor: AppColors.gold.withOpacity(0.12),
    labelTextStyle: MaterialStateProperty.all(_darkTextTheme.labelMedium),
  ),
  scrollbarTheme: ScrollbarThemeData(
    thumbColor: MaterialStateProperty.all(AppColors.gold.withOpacity(0.3)),
    thickness: MaterialStateProperty.all(6),
    radius: const Radius.circular(16),
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: _darkColorScheme.surface,
    surfaceTintColor: _darkColorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    showDragHandle: true,
  ),
);
