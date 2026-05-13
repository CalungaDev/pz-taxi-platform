import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';

class PzMapActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const PzMapActionButton({super.key, required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PzColors.bgMain,
      elevation: 4,
      borderRadius: BorderRadius.circular(PzRadius.pill),
      child: IconButton(icon: Icon(icon, color: PzColors.brandContrast), onPressed: onPressed),
    );
  }
}
