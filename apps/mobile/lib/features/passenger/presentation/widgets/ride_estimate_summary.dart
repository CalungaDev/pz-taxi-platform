import 'package:flutter/material.dart';
import '../../../../design_system/components/cards/pz_card.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';
import '../../data/models/ride_estimate_model.dart';

class RideEstimateSummary extends StatelessWidget {
  const RideEstimateSummary({
    super.key,
    this.estimate,
    this.isLoading = false,
  });

  final RideEstimateModel? estimate;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const PzCard(
        child: Row(
          children: [
            SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: PzSpacing.xs),
            Text('A calcular preco...', style: PzTypography.bodySmall),
          ],
        ),
      );
    }

    if (estimate == null) {
      return const PzCard(child: Text('Selecciona um destino para calcular estimativa.', style: PzTypography.bodySmall));
    }

    return PzCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Preco estimado', style: PzTypography.caption),
          const SizedBox(height: 2),
          Text(estimate!.formattedPrice, style: PzTypography.titleLarge),
          const SizedBox(height: PzSpacing.xs),
          Text(
            'Distancia: ${estimate!.distanceKm.toStringAsFixed(2)} km  |  Duracao: ${estimate!.durationMinutes} min',
            style: PzTypography.bodySmall,
          ),
        ],
      ),
    );
  }
}

