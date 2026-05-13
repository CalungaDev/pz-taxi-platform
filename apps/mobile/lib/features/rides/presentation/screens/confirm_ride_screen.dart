import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../design_system/components/buttons/pz_primary_button.dart';
import '../../../../design_system/components/cards/pz_ride_category_card.dart';
import '../../../../design_system/components/inputs/pz_address_input.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';

class ConfirmRideScreen extends StatefulWidget {
  const ConfirmRideScreen({super.key});

  @override
  State<ConfirmRideScreen> createState() => _ConfirmRideScreenState();
}

class _ConfirmRideScreenState extends State<ConfirmRideScreen> {
  String selected = 'Comfort';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const GoogleMap(initialCameraPosition: CameraPosition(target: LatLng(-8.89, 13.30), zoom: 12), trafficEnabled: true),
        Positioned(
          left: PzSpacing.sm,
          right: PzSpacing.sm,
          bottom: PzSpacing.sm,
          child: Container(
            padding: const EdgeInsets.all(PzSpacing.sm),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const PzAddressInput(origin: 'Kikuxi', destination: 'Camama'),
              const SizedBox(height: PzSpacing.sm),
              const Text('Escolhe a categoria', style: PzTypography.subtitle),
              const SizedBox(height: PzSpacing.sm),
              SizedBox(
                height: 150,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  PzRideCategoryCard(title: 'Economy', eta: '5 min', price: '4.300 Kz', selected: selected == 'Economy', onTap: () => setState(() => selected = 'Economy')),
                  const SizedBox(width: PzSpacing.sm),
                  PzRideCategoryCard(title: 'Comfort', eta: '8 min', price: '5.600 Kz', selected: selected == 'Comfort', onTap: () => setState(() => selected = 'Comfort')),
                ]),
              ),
              const SizedBox(height: PzSpacing.sm),
              const ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.money_rounded), title: Text('Numerário'), subtitle: Text('Paga directamente ao motorista no fim da viagem.')),
              PzPrimaryButton(label: 'Pedir corrida', onPressed: () => context.go('/ride/searching')),
            ]),
          ),
        ),
      ]),
    );
  }
}
