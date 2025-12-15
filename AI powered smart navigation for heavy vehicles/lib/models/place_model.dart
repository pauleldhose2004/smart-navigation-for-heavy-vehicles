import 'package:latlong2/latlong.dart';

class Place {
  final String id;
  final String name;
  final String address;
  final double rating;
  final int reviewCount;
  final String type; // e.g., "Warehouse", "Gas Station"
  final LatLng location;
  final bool isOpen;
  final String closingTime;

  Place({
    required this.id,
    required this.name,
    required this.address,
    required this.rating,
    required this.reviewCount,
    required this.type,
    required this.location,
    this.isOpen = true,
    this.closingTime = '10:00 PM',
  });
}
