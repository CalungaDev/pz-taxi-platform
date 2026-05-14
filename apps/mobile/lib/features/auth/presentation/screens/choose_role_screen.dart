import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../design_system/components/buttons/pz_primary_button.dart';
import '../../../../design_system/components/cards/pz_card.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';

class ChooseRoleScreen extends StatelessWidget {
  const ChooseRoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolher perfil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(PzSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Como queres usar o PZ Taxi?', style: PzTypography.title),
            const SizedBox(height: PzSpacing.md),
            PzCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sou passageiro', style: PzTypography.subtitle),
                  const SizedBox(height: PzSpacing.xs),
                  const Text('Pedir corridas e acompanhar viagem.', style: PzTypography.bodySmall),
                  const SizedBox(height: PzSpacing.sm),
                  PzPrimaryButton(label: 'Continuar como passageiro', onPressed: () => context.go(RouteNames.register, extra: 'PASSENGER')),
                ],
              ),
            ),
            const SizedBox(height: PzSpacing.sm),
            PzCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sou motorista', style: PzTypography.subtitle),
                  const SizedBox(height: PzSpacing.xs),
                  const Text('Conduzir e receber corridas.', style: PzTypography.bodySmall),
                  const SizedBox(height: PzSpacing.sm),
                  PzPrimaryButton(label: 'Continuar como motorista', onPressed: () => context.go(RouteNames.register, extra: 'DRIVER')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
