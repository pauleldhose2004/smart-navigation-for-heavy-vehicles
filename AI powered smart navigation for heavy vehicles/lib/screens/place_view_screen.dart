import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/place_model.dart';
import '../widgets/route_map.dart';
import '../widgets/place_details_sheet.dart';
import '../constants.dart';

class PlaceViewScreen extends StatefulWidget {
  const PlaceViewScreen({super.key});

  @override
  State<PlaceViewScreen> createState() => _PlaceViewScreenState();
}

class _PlaceViewScreenState extends State<PlaceViewScreen> {
  final MapController _mapController = MapController();
  
  // This will be set from arguments in didChangeDependencies
  Place? _place; 

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Place) {
      _place = args;
      // Move map to place after build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_place != null) {
          _mapController.move(_place!.location, 16.0);
        }
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_place == null) {
      // Fallback or loading if no place passed
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          // Basic Map View
          RouteMap(
            mapController: _mapController,
            markers: [
              Marker(
                point: _place!.location,
                width: 40,
                height: 40,
                child: const Icon(Icons.location_on, color: Colors.red, size: 40),
              ),
            ],
            polylines: [], // No route yet
            tileUrl: AppConstants.openStreetMapUrl, // Default to OSM
            onTap: (_, __) {
              // Maybe hide/show sheet? For now do nothing.
            },
          ),
          
          // Back Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 10,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),

          // Place Details Sheet
          // We wrap it in a Positioned to make sure it sits on top.
          // Note: PlaceDetailsSheet uses DraggableScrollableSheet which needs to be a direct child of Stack usually
          // or properly constrained.
          PlaceDetailsSheet(
            place: _place!,
            onDirections: () {
               // Navigate to route planning with destination set
               Navigator.pushNamed(
                 context, 
                 '/route_planning', 
                 arguments: _place!.name, // Passing name to match existing RoutePlanning logic
               );
            },
            onClose: () {
               // Close just pops back to search results
               Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
