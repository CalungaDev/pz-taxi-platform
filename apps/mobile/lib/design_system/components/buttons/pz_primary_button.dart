import 'package:flutter/material.dart';
import '../../tokens/pz_colors.dart';
import '../../tokens/pz_radius.dart';

class PzPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PzPrimaryButton({super.key, required this.label, required this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: PzColors.brandPrimary,
          foregroundColor: PzColors.brandContrast,
          disabledBackgroundColor: PzColors.disabled,
          disabledForegroundColor: const Color(0xFF777777),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PzRadius.button)),
        ),
        child: isLoading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: PzColors.brandContrast))
            : Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
