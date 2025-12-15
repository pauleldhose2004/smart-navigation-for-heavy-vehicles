import 'package:latlong2/latlong.dart';

enum HazardType {
  accident,
  roadWork,
  weather,
  trafficJam,
  lowBridge,
  weightRestriction,
  other
}

class HazardReport {
  final String id;
  final LatLng location;
  final HazardType type;
  final String description;
  final DateTime timestamp;
  final String reportedBy;

  HazardReport({
    required this.id,
    required this.location,
    required this.type,
    required this.description,
    required this.timestamp,
    required this.reportedBy,
  });
}
