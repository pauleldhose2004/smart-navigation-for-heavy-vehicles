import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';


class MapService {
  // Helper methods for map interaction
  
  static List<Marker> createMarkersFromHazards(List<dynamic> hazards) {
    // Convert hazards to markers
    // This is a placeholder for logic that might be complex
    return [];
  }

  static LatLng getInitialCenter() {
    return const LatLng(37.7749, -122.4194);
  }
  
  static double getInitialZoom() {
    return 13.0;
  }
}
