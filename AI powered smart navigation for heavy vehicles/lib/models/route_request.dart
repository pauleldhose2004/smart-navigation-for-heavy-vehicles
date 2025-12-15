import 'package:latlong2/latlong.dart';
import 'truck_profile.dart';

class RouteRequest {
  final LatLng origin;
  final LatLng destination;
  final TruckProfile truckProfile;

  RouteRequest({
    required this.origin,
    required this.destination,
    required this.truckProfile,
  });
}
