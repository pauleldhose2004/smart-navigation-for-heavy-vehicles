import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'HeavyNav AI';
  
  // Enable this to use the simulated Cyber Map instead of Google Maps
  static const bool useMockMap = false;

  // Open Street Map Constants
  static const String openStreetMapUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String satelliteMapUrl = 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';
  static const String nominatimUrl = 'https://nominatim.openstreetmap.org/search';
  static const String osrmUrl = 'http://router.project-osrm.org/route/v1/driving';

  // Mock API Endpoints
  static const String baseUrl = 'https://api.heavynav.mock';
  static const String routeEndpoint = '/route';
  static const String hazardEndpoint = '/hazards';

  // Default Truck Values
  static const double defaultHeight = 4.0; // meters
  static const double defaultWidth = 2.5; // meters
  static const double defaultLength = 12.0; // meters
  static const double defaultWeight = 20000.0; // kg

  // Map Defaults
  static const double defaultZoom = 14.0;
  static const double defaultLat = 37.7749;
  static const double defaultLng = -122.4194;
}

class AppColors {
  static const Color primary = Color(0xFF1976D2);
  static const Color secondary = Color(0xFFFFC107);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF57C00);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
}
