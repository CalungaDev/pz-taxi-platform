import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../design_system/components/buttons/pz_secondary_button.dart';
import '../../../../design_system/components/cards/pz_card.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class PassengerHomeScreen extends ConsumerWidget {
  const PassengerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    return Scaffold(
      appBar: AppBar(title: const Text('Passenger Home')),
      body: Padding(
        padding: const EdgeInsets.all(PzSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ola, ${user?.name ?? 'Passageiro'}', style: PzTypography.titleLarge),
            const SizedBox(height: PzSpacing.sm),
            const Text('Para onde vais?', style: PzTypography.title),
            const SizedBox(height: PzSpacing.md),
            const PzCard(child: Text('Em breve poderas pedir corrida por aqui.', style: PzTypography.bodySmall)),
            const Spacer(),
            PzSecondaryButton(
              label: 'Sair',
              onPressed: () async {
                await ref.read(authControllerProvider.notifier).logout();
                if (context.mounted) context.go(RouteNames.login);
              },
            ),
          ],
        ),
      ),
    );
  }
}
