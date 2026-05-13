import 'package:flutter/material.dart';
import '../../../../design_system/components/buttons/pz_primary_button.dart';
import '../../../../design_system/components/cards/pz_driver_card.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  bool online = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modo Motorista')),
      body: Padding(
        padding: const EdgeInsets.all(PzSpacing.md),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(online ? 'Estás online' : 'Estás offline', style: PzTypography.titleLarge),
          const SizedBox(height: PzSpacing.sm),
          const Text('Quando estiveres online, podes receber pedidos de corrida.', style: PzTypography.bodySmall),
          const SizedBox(height: PzSpacing.md),
          const PzDriverCard(driverName: 'Motorista PZ', vehicle: 'Toyota Corolla', plate: 'LD-00-01-PZ', rating: '5.0'),
          const Spacer(),
          PzPrimaryButton(label: online ? 'Ficar offline' : 'Ficar online', onPressed: () => setState(() => online = !online)),
        ]),
      ),
    );
  }
}
