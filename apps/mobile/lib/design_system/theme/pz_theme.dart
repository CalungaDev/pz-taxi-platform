import 'package:flutter/material.dart';
import '../tokens/pz_colors.dart';
import '../tokens/pz_radius.dart';
import '../tokens/pz_typography.dart';

ThemeData buildPzTheme() {
  const colorScheme = ColorScheme.light(
    primary: PzColors.brandPrimary,
    onPrimary: PzColors.brandContrast,
    surface: PzColors.bgMain,
    onSurface: PzColors.brandContrast,
    error: PzColors.danger,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: PzColors.bgSurface,
    appBarTheme: const AppBarTheme(
      backgroundColor: PzColors.bgMain,
      foregroundColor: PzColors.brandContrast,
      centerTitle: false,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      headlineLarge: PzTypography.display,
      headlineMedium: PzTypography.titleLarge,
      titleLarge: PzTypography.title,
      titleMedium: PzTypography.subtitle,
      bodyLarge: PzTypography.body,
      bodyMedium: PzTypography.bodySmall,
      labelSmall: PzTypography.caption,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: PzColors.bgMain,
      hintStyle: PzTypography.bodySmall,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PzRadius.card),
        borderSide: const BorderSide(color: PzColors.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PzRadius.card),
        borderSide: const BorderSide(color: PzColors.brandContrast),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PzRadius.card),
        borderSide: const BorderSide(color: PzColors.danger),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: PzColors.brandPrimary,
        foregroundColor: PzColors.brandContrast,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PzRadius.button)),
      ),
    ),
  );
}
