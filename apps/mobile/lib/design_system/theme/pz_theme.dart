import 'package:flutter/material.dart';
import '../tokens/pz_colors.dart';
import '../tokens/pz_radius.dart';

ThemeData buildPzTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: PzColors.bgSurface,
    colorScheme: const ColorScheme.light(
      primary: PzColors.brandPrimary,
      onPrimary: PzColors.brandContrast,
      surface: PzColors.bgMain,
      onSurface: PzColors.brandContrast,
      error: PzColors.danger,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: PzColors.bgMain,
      foregroundColor: PzColors.brandContrast,
      elevation: 0,
      centerTitle: false,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: PzColors.bgMain,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(PzRadius.sheet)),
      ),
    ),
  );
}
