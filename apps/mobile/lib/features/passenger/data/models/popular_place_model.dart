import '../../../../core/location/pz_lat_lng.dart';

class PopularPlaceModel {
  const PopularPlaceModel({
    required this.name,
    required this.area,
    required this.lat,
    required this.lng,
  });

  final String name;
  final String area;
  final double lat;
  final double lng;

  PzLatLng get coordinates => PzLatLng(lat: lat, lng: lng);
}
