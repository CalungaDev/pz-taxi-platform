import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';
import '../../tokens/pz_spacing.dart';
import '../../tokens/pz_typography.dart';

class PzRideCategoryCard extends StatelessWidget {
  final String title;
  final String eta;
  final String price;
  final bool selected;
  final VoidCallback? onTap;

  const PzRideCategoryCard({super.key, required this.title, required this.eta, required this.price, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PzRadius.card),
      child: Container(
        width: 142,
        padding: const EdgeInsets.all(PzSpacing.sm),
        decoration: BoxDecoration(
          color: PzColors.bgMain,
          borderRadius: BorderRadius.circular(PzRadius.card),
          border: Border.all(color: selected ? PzColors.brandContrast : PzColors.borderLight, width: selected ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.directions_car_filled_rounded, size: 42, color: PzColors.brandContrast),
          const SizedBox(height: PzSpacing.xs),
          Text(title, style: PzTypography.bodyBold),
          Text(eta, style: PzTypography.caption),
          const SizedBox(height: PzSpacing.xs),
          Text(price, style: PzTypography.subtitle),
        ]),
      ),
    );
  }
}
