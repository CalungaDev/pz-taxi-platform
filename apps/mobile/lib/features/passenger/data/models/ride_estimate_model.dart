import '../../../../core/utils/format_currency.dart';

class RideEstimatePricingModel {
  const RideEstimatePricingModel({
    required this.baseFare,
    required this.pricePerKm,
    required this.minimumFare,
    required this.categoryMultiplier,
  });

  final num baseFare;
  final num pricePerKm;
  final num minimumFare;
  final num categoryMultiplier;

  factory RideEstimatePricingModel.fromJson(Map<String, dynamic> json) {
    return RideEstimatePricingModel(
      baseFare: (json['baseFare'] as num?) ?? 0,
      pricePerKm: (json['pricePerKm'] as num?) ?? 0,
      minimumFare: (json['minimumFare'] as num?) ?? 0,
      categoryMultiplier: (json['categoryMultiplier'] as num?) ?? 1,
    );
  }
}

class RideEstimateModel {
  const RideEstimateModel({
    required this.city,
    required this.category,
    required this.distanceKm,
    required this.durationMinutes,
    required this.estimatedPrice,
    required this.currency,
    required this.pricing,
  });

  final String city;
  final String category;
  final double distanceKm;
  final int durationMinutes;
  final num estimatedPrice;
  final String currency;
  final RideEstimatePricingModel pricing;

  String get formattedPrice => formatKz(estimatedPrice);

  factory RideEstimateModel.fromJson(Map<String, dynamic> json) {
    return RideEstimateModel(
      city: (json['city'] as String?) ?? 'Luanda',
      category: (json['category'] as String?) ?? 'ECONOMY',
      distanceKm: ((json['distanceKm'] as num?) ?? 0).toDouble(),
      durationMinutes: ((json['durationMinutes'] as num?) ?? 0).round(),
      estimatedPrice: (json['estimatedPrice'] as num?) ?? 0,
      currency: (json['currency'] as String?) ?? 'AOA',
      pricing: RideEstimatePricingModel.fromJson((json['pricing'] as Map<String, dynamic>?) ?? <String, dynamic>{}),
    );
  }
}
