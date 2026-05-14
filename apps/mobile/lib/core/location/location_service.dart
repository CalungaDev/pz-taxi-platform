import 'package:geolocator/geolocator.dart';
import 'pz_lat_lng.dart';

class LocationException implements Exception {
  const LocationException(this.message);
  final String message;
}

class LocationService {
  Future<PzLatLng> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationException('Activa a localizacao para encontrar motoristas perto de ti.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationException('Permissao de localizacao negada.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationException('Permissao de localizacao negada permanentemente. Activa nas definicoes do telemovel.');
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
        ),
      );
      return PzLatLng(lat: position.latitude, lng: position.longitude);
    } catch (_) {
      throw const LocationException('Nao foi possivel obter a tua localizacao.');
    }
  }
}
