import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';

class PzTextButton extends StatelessWidget {
  const PzTextButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: PzColors.brandContrast,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PzRadius.button)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
