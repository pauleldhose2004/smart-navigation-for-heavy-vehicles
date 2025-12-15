import 'dart:async';
import 'dart:math' show cos, sqrt, sin, atan2, pi;
import 'package:intl/intl.dart';
/// A function to limit the rate at which a function can be called.
///
/// Returns a new function that, when invoked, will execute `func`
/// only after `wait` milliseconds have passed since the last invocation.
/// If `immediate` is true, `func` will be called on the leading edge
/// instead of the trailing edge.
Function debounce(Function func, int wait, {bool immediate = false}) {
  Timer? _timer;
  bool _triggeredImmediate = false;
  return ([List<dynamic> args = const [], Map<Symbol, dynamic> namedArgs = const {}]) {
    final bool callNow = immediate && _timer == null;
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: wait), () {
      if (!immediate || _triggeredImmediate) {
        Function.apply(func, args, namedArgs);
      }
      _timer = null;
      _triggeredImmediate = false;
    });
    if (callNow) {
      Function.apply(func, args, namedArgs);
      _triggeredImmediate = true;
    }
  };
}
/// A function to format [DateTime] objects into human-readable strings.
///
/// Uses the `intl` package for flexible date formatting.
///
/// Parameters:
///   [date]: The [DateTime] object to format.
///   [format]: A format string (e.g., 'yyyy-MM-dd HH:mm').
///
/// Returns:
///   The formatted date string, or an error message if formatting fails.
String formatDate(DateTime date, String format) {
  try {
    return DateFormat(format).format(date);
  } catch (e) {
    // Log the error for debugging purposes
    print('Error formatting date: $e');
    return 'Invalid Date or Format'; // Return a default error message
  }
}
/// A function to calculate the distance between two geographical coordinates
/// (latitude and longitude) using the Haversine formula.
///
/// Parameters:
///   [lat1]: Latitude of the first point in degrees.
///   [lon1]: Longitude of the first point in degrees.
///   [lat2]: Latitude of the second point in degrees.
///   [lon2]: Longitude of the second point in degrees.
///
/// Returns:
///   The calculated distance in kilometers, or -1.0 if input is invalid.
double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  try {
    const R = 6371; // Earth's mean radius in kilometers
    final latDistance = _degreesToRadians(lat2 - lat1);
    final lonDistance = _degreesToRadians(lon2 - lon1);
    final a = sin(latDistance / 2) * sin(latDistance / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
            sin(lonDistance / 2) * sin(lonDistance / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c; // Distance in kilometers
  } on ArgumentError catch (e) {
    print('Error calculating distance: ${e.message}');
    return -1.0; // Indicate an error
  } catch (e) {
    print('An unexpected error occurred during distance calculation: $e');
    return -1.0;
  }
}
/// Converts degrees to radians.
double _degreesToRadians(double degrees) {
  return degrees * pi / 180;
}
/// A function to validate truck profile data.
///
/// Parameters:
///   [profile]: A map containing truck profile details.
///
/// Returns:
///   True if the profile is valid, false otherwise.
bool isValidTruckProfile(Map<String, dynamic> profile) {
  try {
    if (profile['height_cm'] == null ||
        profile['weight_kg'] == null ||
        profile['length_m'] == null ||
        profile['width_m'] == null) {
      return false; // Missing required keys
    }
    // Check if values are numbers and positive
    if (!(profile['height_cm'] is num && profile['height_cm'] > 0) ||
        !(profile['weight_kg'] is num && profile['weight_kg'] > 0) ||
        !(profile['length_m'] is num && profile['length_m'] > 0) ||
        !(profile['width_m'] is num && profile['width_m'] > 0)) {
      return false;
    }
    return true;
  } on TypeError catch (e) {
    print('Type error during truck profile validation: $e');
    return false; // Handle cases where map values are not of expected type
  } catch (e) {
    print('An unexpected error occurred during truck profile validation: $e');
    return false;
  }
}
/// A function to validate geographical coordinates.
///
/// Parameters:
///   [lat]: The latitude value.
///   [lon]: The longitude value.
///
/// Returns:
///   True if the location is valid (latitude between -90 and 90,
///   longitude between -180 and 180), false otherwise.
bool isLocationValid(double lat, double lon) {
  return lat >= -90.0 && lat <= 90.0 && lon >= -180.0 && lon <= 180.0;
}