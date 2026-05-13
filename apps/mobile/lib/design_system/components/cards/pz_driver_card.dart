import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';
import '../../tokens/pz_spacing.dart';
import '../../tokens/pz_typography.dart';

class PzDriverCard extends StatelessWidget {
  final String driverName;
  final String vehicle;
  final String plate;
  final String rating;

  const PzDriverCard({super.key, required this.driverName, required this.vehicle, required this.plate, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PzSpacing.sm),
      decoration: BoxDecoration(color: PzColors.bgMain, borderRadius: BorderRadius.circular(PzRadius.card)),
      child: Row(children: [
        const CircleAvatar(radius: 28, backgroundColor: PzColors.brandPrimary, child: Icon(Icons.person, color: PzColors.brandContrast)),
        const SizedBox(width: PzSpacing.sm),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(driverName, style: PzTypography.bodyBold),
          Text('$vehicle • $plate', style: PzTypography.bodySmall),
          Text('★ $rating', style: PzTypography.caption),
        ])),
        IconButton(onPressed: () {}, icon: const Icon(Icons.phone_rounded)),
      ]),
    );
  }
}
