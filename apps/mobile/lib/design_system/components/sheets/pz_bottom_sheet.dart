import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';
import '../../tokens/pz_spacing.dart';

class PzBottomSheet extends StatelessWidget {
  final Widget child;

  const PzBottomSheet({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(PzSpacing.md, PzSpacing.xs, PzSpacing.md, PzSpacing.md),
      decoration: const BoxDecoration(
        color: PzColors.bgMain,
        borderRadius: BorderRadius.vertical(top: Radius.circular(PzRadius.sheet)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 44, height: 4, decoration: BoxDecoration(color: PzColors.borderLight, borderRadius: BorderRadius.circular(PzRadius.pill))),
        const SizedBox(height: PzSpacing.sm),
        child,
      ]),
    );
  }
}
