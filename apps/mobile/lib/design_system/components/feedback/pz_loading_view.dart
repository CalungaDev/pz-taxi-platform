import 'package:flutter/material.dart';
import '../../tokens/pz_spacing.dart';
import '../../tokens/pz_typography.dart';

class PzLoadingView extends StatelessWidget {
  const PzLoadingView({super.key, this.message = 'A carregar...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: PzSpacing.sm),
          Text(message, style: PzTypography.bodySmall),
        ],
      ),
    );
  }
}
