import 'package:latlong2/latlong.dart';

class TripSummary {
  final String id;
  final LatLng startLocation;
  final LatLng endLocation;
  final DateTime startTime;
  final DateTime endTime;
  final double distanceKm;
  final double fuelConsumedLiters;

  TripSummary({
    required this.id,
    required this.startLocation,
    required this.endLocation,
    required this.startTime,
    required this.endTime,
    required this.distanceKm,
    required this.fuelConsumedLiters,
  });
}
