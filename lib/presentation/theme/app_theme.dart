import 'package:flutter/material.dart';
import 'package:kaiginfood/presentation/theme/app_colors.dart';
import 'package:kaiginfood/presentation/theme/app_theme_extension.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final lightTheme = ThemeData.light(useMaterial3: false).copyWith(
    scaffoldBackgroundColor: AppColors.scaffoldLight,
    primaryColor: AppColors.primaryOrange,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryOrange,
      brightness: Brightness.light,
    ),
    extensions: [_lightThemeExtension],
    textTheme: GoogleFonts.interTextTheme(),
  );

  static final _lightThemeExtension = AppThemeExtension(
    colors: {
      Palette.primary: AppColors.primaryOrange,
      Palette.primaryDark: AppColors.darkOrange,
      Palette.primaryTextColor: AppColors.black,
      Palette.secondaryTextColor: AppColors.textSecondary,
      Palette.hintTextColor: AppColors.gray410,
      Palette.errorColor: AppColors.crimsonRed,
      Palette.vegColor: AppColors.vegGreen,
      Palette.ratingColor: AppColors.ratingAmber,
      Palette.primaryBackground: AppColors.white,
      Palette.secondaryBackground: AppColors.white70,
      Palette.scaffoldBackground: AppColors.scaffoldLight,
      Palette.cardBackground: AppColors.white,
      Palette.dividerColor: AppColors.gray70,
      Palette.primaryTextFieldBackground: AppColors.fieldLight,
      Palette.primaryButtonBackground: AppColors.primaryOrange,
      Palette.primaryButtonText: AppColors.white,
    },
  );

  static final darkTheme = ThemeData.dark(useMaterial3: false).copyWith(
    scaffoldBackgroundColor: AppColors.scaffoldDark,
    primaryColor: AppColors.primaryOrange,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryOrange,
      brightness: Brightness.dark,
    ),
    extensions: [_darkThemeExtension],
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
  );

  static final _darkThemeExtension = AppThemeExtension(
    colors: {
      Palette.primary: AppColors.primaryOrange,
      Palette.primaryDark: AppColors.darkOrange,
      Palette.primaryTextColor: AppColors.white,
      Palette.secondaryTextColor: AppColors.white70,
      Palette.hintTextColor: AppColors.gray410,
      Palette.errorColor: AppColors.crimsonRed,
      Palette.vegColor: AppColors.vegGreen,
      Palette.ratingColor: AppColors.ratingAmber,
      Palette.primaryBackground: AppColors.black,
      Palette.secondaryBackground: AppColors.black54,
      Palette.scaffoldBackground: AppColors.scaffoldDark,
      Palette.cardBackground: AppColors.cardDark,
      Palette.dividerColor: AppColors.white12,
      Palette.primaryTextFieldBackground: AppColors.fieldDark,
      Palette.primaryButtonBackground: AppColors.primaryOrange,
      Palette.primaryButtonText: AppColors.white,
    },
  );
}
