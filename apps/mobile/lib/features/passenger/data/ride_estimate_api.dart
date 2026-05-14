import '../../../core/network/api_client.dart';
import 'models/ride_estimate_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final rideEstimateApiProvider = Provider<RideEstimateApi>((ref) {
  final client = ref.watch(apiClientProvider);
  return RideEstimateApi(client);
});

class RideEstimateApi {
  RideEstimateApi(this._apiClient);

  final ApiClient _apiClient;

  Future<RideEstimateModel> estimateRide({
    required double pickupLat,
    required double pickupLng,
    required double destinationLat,
    required double destinationLng,
    required String category,
  }) async {
    try {
      final response = await _apiClient.dio.post('/rides/estimate', data: {
        'pickupLat': pickupLat,
        'pickupLng': pickupLng,
        'destinationLat': destinationLat,
        'destinationLng': destinationLng,
        'category': category,
      });

      return RideEstimateModel.fromJson(response.data as Map<String, dynamic>);
    } catch (error) {
      throw _apiClient.mapError(error);
    }
  }
}
