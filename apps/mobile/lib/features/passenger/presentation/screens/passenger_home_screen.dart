import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../design_system/components/buttons/pz_primary_button.dart';
import '../../../../design_system/components/inputs/pz_address_input.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';

class PassengerHomeScreen extends StatelessWidget {
  const PassengerHomeScreen({super.key});

  static const luanda = LatLng(-8.8390, 13.2894);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const GoogleMap(
          initialCameraPosition: CameraPosition(target: luanda, zoom: 13),
          trafficEnabled: true,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(PzSpacing.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('PZ Táxi', style: PzTypography.titleLarge),
              const SizedBox(height: PzSpacing.md),
              PzAddressInput(origin: 'A tua localização', destination: 'Para onde vais?', onTapDestination: () => context.go('/passenger/search')),
              const Spacer(),
              PzPrimaryButton(label: 'Pedir corrida', onPressed: () => context.go('/ride/confirm')),
            ]),
          ),
        ),
      ]),
    );
  }
}
