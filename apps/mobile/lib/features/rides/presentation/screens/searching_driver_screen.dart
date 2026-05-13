import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../design_system/components/buttons/pz_secondary_button.dart';
import '../../../../design_system/components/feedback/pz_status_badge.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';

class SearchingDriverScreen extends StatelessWidget {
  const SearchingDriverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const GoogleMap(initialCameraPosition: CameraPosition(target: LatLng(-8.89, 13.30), zoom: 13), trafficEnabled: true),
        Positioned(
          left: PzSpacing.sm,
          right: PzSpacing.sm,
          bottom: PzSpacing.sm,
          child: Container(
            padding: const EdgeInsets.all(PzSpacing.md),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const PzStatusBadge(label: 'A procurar'),
              const SizedBox(height: PzSpacing.sm),
              const Text('Procurando motorista', style: PzTypography.title),
              const Text('Estamos a encontrar o motorista mais próximo.', style: PzTypography.bodySmall),
              const SizedBox(height: PzSpacing.md),
              const LinearProgressIndicator(),
              const SizedBox(height: PzSpacing.md),
              PzSecondaryButton(label: 'Cancelar viagem', onPressed: () => context.go('/passenger')),
            ]),
          ),
        ),
      ]),
    );
  }
}
