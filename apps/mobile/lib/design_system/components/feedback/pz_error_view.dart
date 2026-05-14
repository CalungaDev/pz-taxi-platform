import 'package:flutter/material.dart';
import '../../tokens/pz_spacing.dart';
import '../../tokens/pz_typography.dart';
import '../buttons/pz_secondary_button.dart';

class PzErrorView extends StatelessWidget {
  const PzErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PzSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, style: PzTypography.body, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: PzSpacing.sm),
              PzSecondaryButton(label: 'Tentar novamente', onPressed: onRetry),
            ]
          ],
        ),
      ),
    );
  }
}
