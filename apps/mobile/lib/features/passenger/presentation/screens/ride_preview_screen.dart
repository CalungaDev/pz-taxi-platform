import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/location/pz_lat_lng.dart';
import '../../../../design_system/components/buttons/pz_primary_button.dart';
import '../../../../design_system/components/feedback/pz_error_view.dart';
import '../../../../design_system/tokens/pz_colors.dart';
import '../../../../design_system/tokens/pz_spacing.dart';
import '../../../../design_system/tokens/pz_typography.dart';
import '../../data/models/popular_place_model.dart';
import '../controllers/passenger_home_controller.dart';
import '../widgets/map_action_button.dart';
import '../widgets/passenger_map_view.dart';
import '../widgets/ride_category_card.dart';
import '../widgets/ride_estimate_summary.dart';

class RidePreviewScreen extends ConsumerStatefulWidget {
  const RidePreviewScreen({super.key});

  @override
  ConsumerState<RidePreviewScreen> createState() => _RidePreviewScreenState();
}

class _RidePreviewScreenState extends ConsumerState<RidePreviewScreen> {
  MapController? _mapController;

  Future<void> _recenterMap(PzLatLng? location) async {
    if (_mapController == null || location == null) return;
    _mapController!.move(LatLng(location.lat, location.lng), 15);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passengerHomeControllerProvider);
    final controller = ref.read(passengerHomeControllerProvider.notifier);
    final destination = state.destination;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    if (destination == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Preview da viagem')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(PzSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Destino nao seleccionado.', style: PzTypography.subtitle),
                const SizedBox(height: PzSpacing.xs),
                PzPrimaryButton(
                  label: 'Escolher destino',
                  onPressed: () => context.go(RouteNames.passengerHome),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: PassengerMapView(
              currentLocation: state.currentLocation,
              pickup: state.pickup,
              destination: destination.coordinates,
              onMapCreated: (mapController) {
                _mapController = mapController;
                _recenterMap(state.currentLocation ?? state.pickup);
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(PzSpacing.sm),
              child: Row(
                children: [
                  MapActionButton(
                    icon: Icons.arrow_back,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: PzSpacing.xs),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: PzSpacing.sm, vertical: 12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
                      child: Text('Destino: ${destination.name}', style: PzTypography.bodyBold),
                    ),
                  ),
                  const SizedBox(width: PzSpacing.xs),
                  MapActionButton(
                    icon: Icons.my_location_outlined,
                    onPressed: () async {
                      await controller.loadCurrentLocation();
                      await _recenterMap(ref.read(passengerHomeControllerProvider).currentLocation);
                    },
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                PzSpacing.sm,
                PzSpacing.sm,
                PzSpacing.sm,
                PzSpacing.md + bottomInset,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 5,
                        decoration: BoxDecoration(
                          color: PzColors.borderLight,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: PzSpacing.sm),
                    const Text('Preview da viagem', style: PzTypography.bodyBold),
                    const SizedBox(height: PzSpacing.xs),
                    _TripAddress(pickup: state.pickup, destination: destination),
                    const SizedBox(height: PzSpacing.xs),
                    if (state.errorMessage != null)
                      PzErrorView(
                        message: state.errorMessage!,
                        onRetry: () async => controller.estimateRide(),
                      ),
                    const SizedBox(height: PzSpacing.xs),
                    SizedBox(
                      height: 110,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: rideCategories.length,
                        itemBuilder: (_, index) {
                          final category = rideCategories[index];
                          final isSelected = state.selectedCategory == category.code;
                          final shouldShowPrice = state.estimate != null && state.estimate!.category == category.code;
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index == rideCategories.length - 1 ? 0 : PzSpacing.xs,
                            ),
                            child: RideCategoryCard(
                              category: category,
                              isSelected: isSelected,
                              estimatePriceLabel: shouldShowPrice ? state.estimate!.formattedPrice : null,
                              onTap: () => controller.setCategory(category.code),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: PzSpacing.xs),
                    RideEstimateSummary(estimate: state.estimate, isLoading: state.isEstimating),
                    const SizedBox(height: PzSpacing.xs),
                    PzPrimaryButton(
                      label: 'Pedir viagem',
                      onPressed: state.estimate == null
                          ? null
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Criacao da corrida entra no Sprint 6.')),
                              );
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TripAddress extends StatelessWidget {
  const _TripAddress({required this.pickup, required this.destination});

  final PzLatLng? pickup;
  final PopularPlaceModel destination;

  @override
  Widget build(BuildContext context) {
    final pickupLabel = pickup == null ? 'Localizacao actual indisponivel' : 'Localizacao actual';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(PzSpacing.sm),
      decoration: BoxDecoration(
        color: PzColors.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PzColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Origem', style: PzTypography.caption),
          const SizedBox(height: 2),
          Text(pickupLabel, style: PzTypography.body),
          const SizedBox(height: PzSpacing.xs),
          const Text('Destino', style: PzTypography.caption),
          const SizedBox(height: 4),
          Text('${destination.name} - ${destination.area}', style: PzTypography.bodyBold),
        ],
      ),
    );
  }
}
