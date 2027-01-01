import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:vector_map_tiles/vector_map_tiles.dart';

class MapWidget extends StatelessWidget {
  final LatLng? driver;
  final LatLng? pickup;
  final LatLng? dropoff;
  final List<LatLng> routePoints;
  final MapController? controller;

  const MapWidget({
    super.key,
    this.driver,
    this.pickup,
    this.dropoff,
    this.routePoints = const [],
    this.controller,
  });

  List<LatLng> _allPoints() {
    final pts = <LatLng>[];
    if (driver != null) pts.add(driver!);
    if (pickup != null) pts.add(pickup!);
    if (dropoff != null) pts.add(dropoff!);
    return pts;
  }

  @override
  Widget build(BuildContext context) {
    final all = _allPoints();
    final center = all.isNotEmpty
        ? LatLng(
            all.map((e) => e.latitude).reduce((a, b) => a + b) / all.length,
            all.map((e) => e.longitude).reduce((a, b) => a + b) / all.length,
          )
        : const LatLng(35.6892, 51.3890);

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 14,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        VectorTileLayer(
          styleUrl: 'https://hotdbuy.ir/tiles/styles/basic-preview/style.json',
        ),
        if (routePoints.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: routePoints,
                strokeWidth: 5,
                color: const Color(0xFF1E88E5),
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (pickup != null)
              Marker(
                point: pickup!,
                width: 40, height: 40,
                child: const Icon(Icons.store, color: Colors.blue, size: 36),
              ),
            if (dropoff != null)
              Marker(
                point: dropoff!,
                width: 40, height: 40,
                child: const Icon(Icons.location_on, color: Colors.red, size: 40),
              ),
            if (driver != null)
              Marker(
                point: driver!,
                width: 40, height: 40,
                child: const Icon(Icons.delivery_dining, color: Colors.green, size: 40),
              ),
          ],
        ),
      ],
    );
  }
}
