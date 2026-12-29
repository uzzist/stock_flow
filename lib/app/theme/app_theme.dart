import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_theme_extension.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final ThemeData lightTheme = _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      primary: AppColors.brand,
      error: AppColors.errorLight,
    ),
    SemanticColors.light,
  );

  static final ThemeData darkTheme = _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: Brightness.dark,
    ),
    SemanticColors.dark,
  );

  static ThemeData _build(ColorScheme colors, SemanticColors semanticColors) {
    const textTheme = AppTypography.textTheme;
    const buttonSize = Size(64, 56);

    return ThemeData(
      colorScheme: colors,
      textTheme: textTheme,
      extensions: [semanticColors],
      appBarTheme: const AppBarTheme(centerTitle: false),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.borderLg),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      searchBarTheme: const SearchBarThemeData(
        elevation: WidgetStatePropertyAll(0),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: buttonSize),
      ),
      segmentedButtonTheme: const SegmentedButtonThemeData(
        style: ButtonStyle(minimumSize: WidgetStatePropertyAll(buttonSize)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: buttonSize),
      ),
    );
  }
}
