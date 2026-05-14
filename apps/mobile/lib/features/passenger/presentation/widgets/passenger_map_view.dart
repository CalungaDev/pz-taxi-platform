import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/location/pz_lat_lng.dart';

class PassengerMapView extends StatefulWidget {
  const PassengerMapView({
    super.key,
    required this.currentLocation,
    required this.pickup,
    required this.destination,
    required this.onMapCreated,
  });

  final PzLatLng? currentLocation;
  final PzLatLng? pickup;
  final PzLatLng? destination;
  final ValueChanged<MapController> onMapCreated;

  @override
  State<PassengerMapView> createState() => _PassengerMapViewState();
}

class _PassengerMapViewState extends State<PassengerMapView> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onMapCreated(_mapController);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final initialTarget = widget.currentLocation ?? widget.pickup ?? const PzLatLng(lat: -8.8390, lng: 13.2894);

    final markers = <Marker>[];
    if (widget.pickup != null) {
      markers.add(
        Marker(
          point: LatLng(widget.pickup!.lat, widget.pickup!.lng),
          width: 34,
          height: 34,
          child: const Icon(Icons.location_on, color: Color(0xFF00C853), size: 34),
        ),
      );
    }
    if (widget.destination != null) {
      markers.add(
        Marker(
          point: LatLng(widget.destination!.lat, widget.destination!.lng),
          width: 34,
          height: 34,
          child: const Icon(Icons.location_on, color: Colors.black87, size: 34),
        ),
      );
    }

    final polylines = <Polyline>[];
    if (widget.pickup != null && widget.destination != null) {
      polylines.add(
        Polyline(
          points: [
            LatLng(widget.pickup!.lat, widget.pickup!.lng),
            LatLng(widget.destination!.lat, widget.destination!.lng),
          ],
          strokeWidth: 5,
          color: const Color(0xFF00C853),
        ),
      );
    }

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: LatLng(initialTarget.lat, initialTarget.lng),
        initialZoom: 14,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'ao.pztaxi.mobile',
        ),
        PolylineLayer(polylines: polylines),
        MarkerLayer(markers: markers),
      ],
    );
  }
}
