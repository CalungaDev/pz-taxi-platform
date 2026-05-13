import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';

class PzStatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const PzStatusBadge({super.key, required this.label, this.color = PzColors.brandPrimary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(PzRadius.pill)),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: PzColors.brandContrast)),
    );
  }
}
