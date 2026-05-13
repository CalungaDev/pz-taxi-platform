import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';

class PzSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const PzSecondaryButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: PzColors.brandContrast,
          side: const BorderSide(color: PzColors.borderLight),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PzRadius.button)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}
