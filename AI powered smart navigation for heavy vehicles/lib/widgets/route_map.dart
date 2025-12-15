import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../constants.dart';

class RouteMap extends StatelessWidget {
  final List<Marker> markers;
  final List<Polyline> polylines;
  final MapController? mapController;
  final LatLng initialCenter;
  final void Function(TapPosition, LatLng)? onTap;

  final String? tileUrl;

  const RouteMap({
    super.key,
    this.markers = const [],
    this.polylines = const [],
    this.mapController,
    this.initialCenter = const LatLng(37.7749, -122.4194),
    this.onTap,
    this.tileUrl,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: initialCenter,
        initialZoom: 13.0,
        onTap: onTap,
      ),
      children: [
        TileLayer(
          urlTemplate: tileUrl ?? AppConstants.openStreetMapUrl,
          userAgentPackageName: 'com.example.app', // Replace with your app package
        ),
        PolylineLayer(
          polylines: polylines,
        ),
        MarkerLayer(
          markers: markers,
        ),
      ],
    );
  }
}
