import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../design_system/components/buttons/pz_secondary_button.dart';
import '../../../../design_system/components/cards/pz_card.dart';
import '../../../../design_system/components/feedback/pz_error_view.dart';
import '../../../../design_system/tokens/pz_colors.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/models/popular_place_model.dart';
import '../controllers/passenger_home_controller.dart';
import '../widgets/ride_destination_sheet.dart';

class PassengerHomeScreen extends ConsumerStatefulWidget {
  const PassengerHomeScreen({super.key});

  @override
  ConsumerState<PassengerHomeScreen> createState() => _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends ConsumerState<PassengerHomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(passengerHomeControllerProvider.notifier).loadCurrentLocation());
  }

  Future<void> _openDestinationSheet() async {
    final selectedPlace = await showModalBottomSheet<PopularPlaceModel>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        return RideDestinationSheet(
          places: popularPlaces,
          onSelectPlace: (place) => Navigator.of(context).pop(place),
        );
      },
    );

    if (selectedPlace == null || !mounted) return;

    final controller = ref.read(passengerHomeControllerProvider.notifier);
    controller.setDestination(selectedPlace);
    await controller.estimateRide();
    if (mounted) context.push(RouteNames.passengerRidePreview);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final state = ref.watch(passengerHomeControllerProvider);
    final controller = ref.read(passengerHomeControllerProvider.notifier);
    final userName = authState.user?.name ?? 'Passageiro';
    final locationLabel = state.currentLocation == null ? 'A obter localizacao...' : 'A tua localizacao activa';

    return Scaffold(
      backgroundColor: PzColors.bgSurface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(PzSpacing.sm),
          children: [
            const Text('PZ Taxi', style: PzTypography.titleLarge),
            const SizedBox(height: PzSpacing.xs),
            PzCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ola, $userName', style: PzTypography.title),
                  const SizedBox(height: PzSpacing.xs),
                  Text(locationLabel, style: PzTypography.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: PzSpacing.sm),
            const Row(
              children: [
                Expanded(
                  child: _FeatureCard(
                    title: 'Viagens',
                    subtitle: 'Corridas na tua area',
                    icon: Icons.local_taxi_outlined,
                  ),
                ),
                SizedBox(width: PzSpacing.xs),
                Expanded(
                  child: _FeatureCard(
                    title: 'Entrega',
                    subtitle: 'Em breve',
                    icon: Icons.inventory_2_outlined,
                    isDisabled: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: PzSpacing.sm),
            GestureDetector(
              onTap: _openDestinationSheet,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(PzSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x66FFCC00)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: PzColors.textSecondary),
                      const SizedBox(width: PzSpacing.xs),
                      Expanded(
                        child: Text(
                          state.destination == null ? 'Para onde vais?' : state.destination!.name,
                          style: PzTypography.body,
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: PzColors.textMuted),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: PzSpacing.sm),
            if (state.errorMessage != null) ...[
              const SizedBox(height: PzSpacing.xs),
              PzErrorView(
                message: state.errorMessage!,
                onRetry: () async => controller.loadCurrentLocation(),
              ),
            ],
            const SizedBox(height: PzSpacing.sm),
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

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.isDisabled = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PzSpacing.sm),
      decoration: BoxDecoration(
        color: isDisabled ? PzColors.disabled.withValues(alpha: 0.18) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PzColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: PzColors.brandContrast),
          const SizedBox(height: PzSpacing.xs),
          Text(title, style: PzTypography.bodyBold),
          const SizedBox(height: 2),
          Text(subtitle, style: PzTypography.bodySmall),
        ],
      ),
    );
  }
}
