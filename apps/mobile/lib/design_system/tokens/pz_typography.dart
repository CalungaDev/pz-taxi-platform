import 'package:flutter/material.dart';
import 'pz_colors.dart';
import 'pz_font_sizes.dart';

class PzTypography {
  static const display = TextStyle(fontSize: PzFontSizes.display, fontWeight: FontWeight.w800, color: PzColors.textPrimary);
  static const titleLarge = TextStyle(fontSize: PzFontSizes.titleLarge, fontWeight: FontWeight.w700, color: PzColors.textPrimary);
  static const title = TextStyle(fontSize: PzFontSizes.title, fontWeight: FontWeight.w700, color: PzColors.textPrimary);
  static const subtitle = TextStyle(fontSize: PzFontSizes.subtitle, fontWeight: FontWeight.w600, color: PzColors.textPrimary);
  static const body = TextStyle(fontSize: PzFontSizes.body, fontWeight: FontWeight.w400, color: PzColors.textPrimary);
  static const bodyBold = TextStyle(fontSize: PzFontSizes.body, fontWeight: FontWeight.w700, color: PzColors.textPrimary);
  static const bodySmall = TextStyle(fontSize: PzFontSizes.bodySmall, fontWeight: FontWeight.w400, color: PzColors.textSecondary);
  static const caption = TextStyle(fontSize: PzFontSizes.caption, fontWeight: FontWeight.w500, color: PzColors.textMuted);
}
