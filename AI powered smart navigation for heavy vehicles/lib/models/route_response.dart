import 'package:latlong2/latlong.dart';

class RouteResponse {
  final List<LatLng> polylinePoints;
  final double distanceKm;
  final double durationMinutes;
  final List<String> warnings;

  RouteResponse({
    required this.polylinePoints,
    required this.distanceKm,
    required this.durationMinutes,
    this.warnings = const [],
  });
}
