import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../models/route_request.dart';
import '../models/route_response.dart';
import '../models/place_model.dart';

import '../constants.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class RouteService extends ChangeNotifier {
  bool _isLoading = false;
  RouteResponse? _currentRoute;

  bool get isLoading => _isLoading;
  RouteResponse? get currentRoute => _currentRoute;

  Future<void> calculateRoute(RouteRequest request) async {
    _isLoading = true;
    notifyListeners();

    try {
      final url = Uri.parse(
          '${AppConstants.osrmUrl}/${request.origin.longitude},${request.origin.latitude};${request.destination.longitude},${request.destination.latitude}?overview=full&geometries=geojson');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && (data['routes'] as List).isNotEmpty) {
          final route = data['routes'][0];
          final geometry = route['geometry'];
          final List<dynamic> coordinates = geometry['coordinates'];
          
          final points = coordinates.map((c) => LatLng(c[1], c[0])).toList();
          final distance = (route['distance'] as num).toDouble() / 1000; // Meters to Km
          final duration = (route['duration'] as num).toDouble() / 60; // Seconds to Minutes

          _currentRoute = RouteResponse(
            polylinePoints: points,
            distanceKm: distance,
            durationMinutes: duration,
            warnings: _generateMockWarnings(request),
          );
        }
      } else {
         print("OSRM Error: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      print("Error calculating route: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  List<String> _generateMockWarnings(RouteRequest request) {
    List<String> warnings = [];
    if (request.truckProfile.height > 4.5) {
      warnings.add("Warning: Low bridge on route (4.8m clearance)");
    }
    if (request.truckProfile.weight > 30000) {
      warnings.add("Warning: Weight restriction ahead (30T limit)");
    }
    return warnings;
  }

  Future<List<Place>> searchPlaces(String query, {LatLng? proximity}) async {
    if (query.isEmpty) return [];

    try {
      String urlString = '${AppConstants.nominatimUrl}?q=$query&format=json&addressdetails=1&limit=5';
      if (proximity != null) {
         // Create a bounding box of roughly 50km (0.4 degrees) around the point
         final double lat = proximity.latitude;
         final double lon = proximity.longitude;
         final double offset = 0.4;
         
         // viewbox=<x1>,<y1>,<x2>,<y2> (left,top,right,bottom) 
         // Nominatim expects: <min lon>,<max lat>,<max lon>,<min lat> (or variants depending on version, usually left,top,right,bottom order in docs varies but often min_lon,max_lat,max_lon,min_lat for OSM)
         // Actually standard format is: viewbox=<left>,<top>,<right>,<bottom>
         // left=min_lon, top=max_lat, right=max_lon, bottom=min_lat
         
         final String viewbox = '${lon - offset},${lat + offset},${lon + offset},${lat - offset}';
         
         urlString += '&viewbox=$viewbox&bounded=1';
      }
      
      final url = Uri.parse(urlString);
      
      final response = await http.get(url, headers: {
        'User-Agent': 'HeavyNavAI/1.0 (com.example.app)' 
      });

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((p) {
           final displayName = p['display_name'] as String? ?? 'Unknown Place';
           final nameParts = displayName.split(',');
           final name = nameParts.isNotEmpty ? nameParts[0] : displayName;
           
           return Place(
             id: p['place_id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
             name: name.isNotEmpty ? name : 'Unknown Place', 
             address: displayName.isNotEmpty ? displayName : 'No Address',
             rating: 0.0,
             reviewCount: 0,
             type: p['type'] ?? 'Place',
             location: LatLng(double.parse(p['lat']), double.parse(p['lon'])),
           );
        }).toList();
      }
    } catch (e) {
      print('Error searching places: $e');
    }
    
    return [];
  }

  Future<LatLng?> getCoordinatesFromAddress(String address) async {
    try {
      // Mock implementation
      if (address.toLowerCase().contains('francisco')) return const LatLng(37.7749, -122.4194);
      if (address.toLowerCase().contains('jose')) return const LatLng(37.3382, -121.8863);
      if (address.toLowerCase().contains('york')) return const LatLng(40.7128, -74.0060);
      
      return null; 
    } catch (e) {
      print('Geocoding error: $e');
      return null;
    }
  }

  Future<LatLng?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition();
    return LatLng(position.latitude, position.longitude);
  }

  void clearRoute() {
    _currentRoute = null;
    notifyListeners();
  }
}
