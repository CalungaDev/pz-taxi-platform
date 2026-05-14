import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/location/pz_lat_lng.dart';
import '../../../../core/network/api_exception.dart';
import '../../data/models/popular_place_model.dart';
import '../../data/models/ride_category_model.dart';
import '../../data/models/ride_estimate_model.dart';
import '../../data/ride_estimate_api.dart';

const fallbackLuandaLocation = PzLatLng(lat: -8.8383, lng: 13.2344);

const popularPlaces = <PopularPlaceModel>[
  PopularPlaceModel(name: 'Kikuxi', area: 'Viana', lat: -8.8921, lng: 13.3261),
  PopularPlaceModel(name: 'Camama', area: 'Talatona', lat: -8.9115, lng: 13.2453),
  PopularPlaceModel(name: 'Kilamba', area: 'Belas', lat: -8.9888, lng: 13.2927),
  PopularPlaceModel(name: 'Viana', area: 'Luanda', lat: -8.8928, lng: 13.3704),
  PopularPlaceModel(name: 'Aeroporto Internacional 4 de Fevereiro', area: 'Maianga', lat: -8.8584, lng: 13.2312),
  PopularPlaceModel(name: 'Mutamba', area: 'Ingombota', lat: -8.8156, lng: 13.2302),
];

const rideCategories = <RideCategoryModel>[
  RideCategoryModel(code: 'ECONOMY', title: 'Economy', description: 'Opcao mais economica', etaLabel: '4-8 min'),
  RideCategoryModel(code: 'COMFORT', title: 'Comfort', description: 'Mais conforto para ti', etaLabel: '5-10 min'),
];

class PassengerHomeState {
  const PassengerHomeState({
    this.currentLocation,
    this.pickup,
    this.destination,
    this.selectedCategory = 'ECONOMY',
    this.estimate,
    this.isLoadingLocation = false,
    this.isEstimating = false,
    this.errorMessage,
  });

  final PzLatLng? currentLocation;
  final PzLatLng? pickup;
  final PopularPlaceModel? destination;
  final String selectedCategory;
  final RideEstimateModel? estimate;
  final bool isLoadingLocation;
  final bool isEstimating;
  final String? errorMessage;

  PassengerHomeState copyWith({
    PzLatLng? currentLocation,
    PzLatLng? pickup,
    PopularPlaceModel? destination,
    String? selectedCategory,
    RideEstimateModel? estimate,
    bool clearEstimate = false,
    bool? isLoadingLocation,
    bool? isEstimating,
    String? errorMessage,
    bool clearError = false,
    bool clearDestination = false,
  }) {
    return PassengerHomeState(
      currentLocation: currentLocation ?? this.currentLocation,
      pickup: pickup ?? this.pickup,
      destination: clearDestination ? null : (destination ?? this.destination),
      selectedCategory: selectedCategory ?? this.selectedCategory,
      estimate: clearEstimate ? null : (estimate ?? this.estimate),
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      isEstimating: isEstimating ?? this.isEstimating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final locationServiceProvider = Provider<LocationService>((ref) => LocationService());

final passengerHomeControllerProvider = NotifierProvider<PassengerHomeController, PassengerHomeState>(
  PassengerHomeController.new,
);

class PassengerHomeController extends Notifier<PassengerHomeState> {
  @override
  PassengerHomeState build() => const PassengerHomeState();

  LocationService get _locationService => ref.read(locationServiceProvider);
  RideEstimateApi get _rideEstimateApi => ref.read(rideEstimateApiProvider);

  Future<void> loadCurrentLocation() async {
    state = state.copyWith(isLoadingLocation: true, clearError: true);
    try {
      final location = await _locationService.getCurrentLocation();
      state = state.copyWith(
        currentLocation: location,
        pickup: location,
        isLoadingLocation: false,
      );

      if (state.destination != null) {
        await estimateRide();
      }
    } on LocationException catch (error) {
      state = state.copyWith(
        currentLocation: fallbackLuandaLocation,
        pickup: fallbackLuandaLocation,
        isLoadingLocation: false,
        errorMessage: error.message,
      );
    } catch (_) {
      state = state.copyWith(
        currentLocation: fallbackLuandaLocation,
        pickup: fallbackLuandaLocation,
        isLoadingLocation: false,
        errorMessage: 'Nao foi possivel obter a tua localizacao.',
      );
    }
  }

  void setDestination(PopularPlaceModel place) {
    state = state.copyWith(destination: place, clearError: true, clearEstimate: true);
  }

  Future<void> setCategory(String category) async {
    if (state.selectedCategory == category) return;
    state = state.copyWith(selectedCategory: category, clearError: true, clearEstimate: true);
    await estimateRide();
  }

  Future<void> estimateRide() async {
    if (state.isEstimating) return;
    final pickup = state.pickup;
    final destination = state.destination;

    if (pickup == null || destination == null) {
      return;
    }

    state = state.copyWith(isEstimating: true, clearError: true);
    try {
      final estimate = await _rideEstimateApi.estimateRide(
        pickupLat: pickup.lat,
        pickupLng: pickup.lng,
        destinationLat: destination.lat,
        destinationLng: destination.lng,
        category: state.selectedCategory,
      );
      state = state.copyWith(estimate: estimate, isEstimating: false);
    } on ApiException catch (error) {
      state = state.copyWith(
        isEstimating: false,
        errorMessage: error.message == 'Nao foi possivel conectar ao servidor.'
            ? 'Sem ligacao ao servidor. Verifica a internet e tenta novamente.'
            : 'Nao foi possivel calcular o preco. Tenta novamente.',
      );
    } catch (_) {
      state = state.copyWith(
        isEstimating: false,
        errorMessage: 'Nao foi possivel calcular o preco. Tenta novamente.',
      );
    }
  }

  void clearDestination() {
    state = state.copyWith(clearDestination: true, clearEstimate: true, clearError: true);
  }
}
