import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class FleetService extends ChangeNotifier {
  // Mock data for other trucks in the fleet
  final List<FleetVehicle> _activeVehicles = [
    FleetVehicle(
      id: 'TRK-001',
      driverName: 'John Doe',
      position: const LatLng(37.7849, -122.4294),
      status: VehicleStatus.moving,
    ),
    FleetVehicle(
      id: 'TRK-002',
      driverName: 'Jane Smith',
      position: const LatLng(37.7649, -122.4094),
      status: VehicleStatus.idle,
    ),
    FleetVehicle(
      id: 'TRK-003',
      driverName: 'Mike Johnson',
      position: const LatLng(37.3482, -121.8963),
      status: VehicleStatus.moving,
    ),
  ];

  List<FleetVehicle> get activeVehicles => _activeVehicles;

  void sendSOS(LatLng location) {
    // In a real app, this would send a signal to the backend
    print('SOS Signal sent from: $location');
    notifyListeners();
  }
}

enum VehicleStatus { moving, idle, stopped, emergency }

class FleetVehicle {
  final String id;
  final String driverName;
  final LatLng position;
  final VehicleStatus status;

  FleetVehicle({
    required this.id,
    required this.driverName,
    required this.position,
    required this.status,
  });
}
