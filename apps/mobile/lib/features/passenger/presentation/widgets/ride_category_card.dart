import 'package:flutter/material.dart';
import '../../../../design_system/tokens/pz_colors.dart';
import '../../../../design_system/tokens/pz_radius.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';
import '../../data/models/ride_category_model.dart';

class RideCategoryCard extends StatelessWidget {
  const RideCategoryCard({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
    this.estimatePriceLabel,
  });

  final RideCategoryModel category;
  final bool isSelected;
  final VoidCallback onTap;
  final String? estimatePriceLabel;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 170,
        padding: const EdgeInsets.all(PzSpacing.sm),
        decoration: BoxDecoration(
          color: PzColors.bgMain,
          borderRadius: BorderRadius.circular(PzRadius.card),
          border: Border.all(
            color: isSelected ? PzColors.brandContrast : PzColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category.title,
              style: PzTypography.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    category.description,
                    style: PzTypography.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Chega em ${category.etaLabel}',
                    style: PzTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: PzSpacing.xs),
            Text(
              estimatePriceLabel == null ? '--' : 'desde ${estimatePriceLabel!}',
              style: PzTypography.bodyBold,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
