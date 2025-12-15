import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/fleet_service.dart';
import '../constants.dart';
import '../widgets/custom_app_bar.dart';


class FleetDashboardScreen extends StatefulWidget {
  const FleetDashboardScreen({super.key});

  @override
  State<FleetDashboardScreen> createState() => _FleetDashboardScreenState();
}

class _FleetDashboardScreenState extends State<FleetDashboardScreen> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final fleetService = Provider.of<FleetService>(context);
    final vehicles = fleetService.activeVehicles;

    return Scaffold(
      appBar: const CustomAppBar(title: 'FLEET DASHBOARD'),
      body: Column(
        children: [
          // Fleet Map
          SizedBox(
            height: 300,
            child: FlutterMap(
              mapController: _mapController,
              options: const MapOptions(
                initialCenter: LatLng(37.7749, -122.4194),
                initialZoom: 10.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: AppConstants.openStreetMapUrl,
                  userAgentPackageName: 'com.example.app',
                ),
                MarkerLayer(
                  markers: vehicles.map((v) => Marker(
                    point: v.position,
                    child: Icon(
                      Icons.local_shipping,
                      color: _getStatusColor(v.status),
                      size: 24,
                    ),
                  )).toList(),
                ),
              ],
            ),
          ),

          // Vehicle List
          Expanded(
            child: ListView.builder(
              itemCount: vehicles.length,
              itemBuilder: (context, index) {
                final vehicle = vehicles[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(vehicle.status),
                      child: const Icon(Icons.local_shipping, color: Colors.white),
                    ),
                    title: Text(vehicle.id, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${vehicle.driverName} • ${_getStatusText(vehicle.status)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.my_location),
                      onPressed: () {
                        _mapController.move(vehicle.position, 15.0);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(VehicleStatus status) {
    switch (status) {
      case VehicleStatus.moving: return Colors.green;
      case VehicleStatus.idle: return Colors.orange;
      case VehicleStatus.stopped: return Colors.red;
      case VehicleStatus.emergency: return Colors.redAccent;
    }
  }

  String _getStatusText(VehicleStatus status) {
    switch (status) {
      case VehicleStatus.moving: return 'Moving';
      case VehicleStatus.idle: return 'Idle';
      case VehicleStatus.stopped: return 'Stopped';
      case VehicleStatus.emergency: return 'EMERGENCY';
    }
  }
}
