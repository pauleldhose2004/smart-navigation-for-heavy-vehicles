import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../widgets/route_map.dart';
import '../widgets/voice_alert_dialog.dart';
import '../widgets/navigation_overlay.dart';
import '../widgets/navigation_instructions_list.dart';
import '../widgets/place_details_sheet.dart';
import '../services/route_service.dart';
import '../services/profile_service.dart';
import '../services/fleet_service.dart';
import '../models/route_request.dart';
import '../models/place_model.dart';
import '../constants.dart';

import 'dart:async';

class RoutePlanningScreen extends StatefulWidget {
  final String? initialDestination;
  const RoutePlanningScreen({super.key, this.initialDestination});

  @override
  State<RoutePlanningScreen> createState() => _RoutePlanningScreenState();
}

class _RoutePlanningScreenState extends State<RoutePlanningScreen> {
  final MapController _mapController = MapController();
  final List<Marker> _markers = [];
  final List<Polyline> _polylines = [];
  bool _isLoading = false;
  String _selectedMode = 'Fastest';
  
  // Navigation State
  // Navigation State
  bool _isNavigating = false;
  double _driverProgress = 0.0;
  Timer? _navigationTimer;

  // Place Details State
  Place? _selectedPlace;
  bool _showRouteSheet = false;

  LatLng? _origin; // = const LatLng(37.7749, -122.4194);
  LatLng? _destination; // = const LatLng(37.3382, -121.8863);

  late TextEditingController _originController;
  late TextEditingController _destController;
  
  // Keys for forcing rebuilds of search fields
  Key _originFieldKey = UniqueKey();
  Key _destFieldKey = UniqueKey();

  // Map Layer State
  String _currentLayerUrl = AppConstants.openStreetMapUrl;
  
  // Nearby Search State
  String? _activeSearchCategory;
  List<Place> _nearbyResults = [];
  DateTime? _lastSearchTime;
  
  void _toggleMapLayer() {
    setState(() {
      if (_currentLayerUrl == AppConstants.openStreetMapUrl) {
        _currentLayerUrl = AppConstants.satelliteMapUrl;
      } else {
        _currentLayerUrl = AppConstants.openStreetMapUrl;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _originController = TextEditingController(text: 'Getting location...');
    _destController = TextEditingController(text: widget.initialDestination ?? '');
    
    // Attempt to get current location immediately
    _moveToCurrentLocation();
    
    // Don't add destination marker initially if empty
    /*
    if (_destController.text.isNotEmpty) {
       _markers.add(Marker(
           key: const ValueKey('dest'),
           point: _destination, 
           width: 30,
           height: 30,
           child: const Icon(Icons.location_on, color: Colors.red, size: 30)
       ));
       _showRouteSheet = true;
    }
    */
    
    // if (widget.initialDestination != null) {
      // WidgetsBinding.instance.addPostFrameCallback((_) => _calculateRoute());
      // We will calculate route when location is found or explicitly requested
    // }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && args.isNotEmpty && _destController.text != args) {
       _destController.text = args;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _calculateRoute();
          setState(() {
            _showRouteSheet = true;
          });
        });
    }
  }

  @override
  void dispose() {
    _originController.dispose();
    _destController.dispose();
    _navigationTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  LatLng? _currentVehiclePosition;

  StreamSubscription<Position>? _positionStreamSubscription;

  void _startNavigation() {
    setState(() {
      _isNavigating = true;
      _driverProgress = 0.0;
      _showRouteSheet = false; // Hide route sheet during nav
    });
    
    // Start listening to real GPS updates
    final LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );
    
    _positionStreamSubscription = Geolocator.getPositionStream(locationSettings: locationSettings)
        .listen((Position position) {
           if (mounted) {
             setState(() {
               _currentVehiclePosition = LatLng(position.latitude, position.longitude);
               
               // Dynamic Nearby Search Update
               if (_activeSearchCategory != null && _currentVehiclePosition != null) {
                  // Check if we should update
                  if (_lastSearchTime == null || DateTime.now().difference(_lastSearchTime!) > const Duration(seconds: 10)) {
                     _searchNearby(_activeSearchCategory!, location: _currentVehiclePosition);
                  }
               }
               
               // Update vehicle marker
               _markers.removeWhere((m) {
                   if (m.key is ValueKey<String>) {
                      return (m.key as ValueKey<String>).value == 'simulated_vehicle';
                   }
                   return false;
               });
               
               if (_currentVehiclePosition != null) {
                 _markers.add(Marker(
                    key: const ValueKey('simulated_vehicle'), // Key kept same for consistency
                    point: _currentVehiclePosition!,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.navigation, color: Colors.blue, size: 40), 
                    rotate: true, 
                 ));
               }
             });
           }
        });
  }
  
  // Helper not needed for real nav but kept if needed for fallback
  LatLng _getInterpolatedPosition(List<LatLng> points, double progress) {
     return points.firstOrNull ?? const LatLng(0,0);
  }

  void _stopNavigation() {
    _positionStreamSubscription?.cancel();
    _navigationTimer?.cancel(); // Cancel timer just in case
    
    setState(() {
      _isNavigating = false;
      _driverProgress = 0.0;
      _showRouteSheet = true; // Show route sheet again
      _markers.removeWhere((m) {
         if (m.key is ValueKey<String>) {
            return (m.key as ValueKey<String>).value == 'simulated_vehicle';
         }
         return false;
      });
    });
  }

  void _moveToCurrentLocation() async {
    final routeService = Provider.of<RouteService>(context, listen: false);
    setState(() => _isLoading = true);
    
    final location = await routeService.getCurrentLocation();
    
    setState(() => _isLoading = false);

    if (location != null) {
      if (mounted) {
        setState(() {
          _origin = location;
          _originController.text = "Current Location";
          _originFieldKey = UniqueKey(); // Force rebuild
          
          // Update origin marker
          _markers.removeWhere((m) {
              if (m.key is ValueKey<String>) {
                 return (m.key as ValueKey<String>).value == 'origin';
              }
              return false;
          });
          _markers.add(Marker(
            key: const ValueKey('origin'),
            point: location,
            width: 30,
            height: 30,
            child: const Icon(Icons.location_on, color: Colors.blue, size: 30),
          ));
        });
        
        _mapController.move(location, 15.0);

        // Calculate route if destination is already set
        if (_destination != null || _selectedPlace != null) {
           _calculateRoute();
        }
      }
    } else {
      if (mounted) {
        setState(() {
           _originController.text = ""; // Clear "Getting location..."
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not get current location')),
        );
      }
    }
  }

  void _calculateRoute() async {
    final routeService = Provider.of<RouteService>(context, listen: false);
    final profileService = Provider.of<ProfileService>(context, listen: false);

    if (profileService.currentProfile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set up truck profile first')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Use selected place location if available, otherwise default
    final dest = _selectedPlace?.location ?? _destination;
    
    if (_origin == null || dest == null) {
      if (mounted) {
         // Only show error if explicitly requested via button or complete form?
         // For now, just return silent if auto-calc fails
      }
      return; 
    }

    final request = RouteRequest(
      origin: _origin!,
      destination: dest,
      truckProfile: profileService.currentProfile!,
    );

    await routeService.calculateRoute(request);
    
    setState(() => _isLoading = false);

    final route = routeService.currentRoute;
    if (route != null) {
      setState(() {
        _polylines.clear();
        _polylines.add(Polyline(
          points: route.polylinePoints,
          color: AppColors.primary,
          strokeWidth: 6.0,
        ));
      });
      
      // Zoom to fit route
      if (route.polylinePoints.isNotEmpty) {
        // Simple bounds calc
        double minLat = 90, maxLat = -90, minLng = 180, maxLng = -180;
        for (var p in route.polylinePoints) {
           if (p.latitude < minLat) minLat = p.latitude;
           if (p.latitude > maxLat) maxLat = p.latitude;
           if (p.longitude < minLng) minLng = p.longitude;
           if (p.longitude > maxLng) maxLng = p.longitude;
        }
        _mapController.fitCamera(CameraFit.bounds(
            bounds: LatLngBounds(LatLng(minLat, minLng), LatLng(maxLat, maxLng)),
            padding: const EdgeInsets.all(50)
        ));
      }

      if (route.warnings.isNotEmpty) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => VoiceAlertDialog(message: route.warnings.first),
          );
        }
      }
    }
  }
  
  void _searchNearby(String category, {LatLng? location}) async {
    // Throttle search if needed, but for now just run it
    if (_lastSearchTime != null && DateTime.now().difference(_lastSearchTime!) < const Duration(seconds: 5)) {
       return; // Debounce 5s
    }
    _lastSearchTime = DateTime.now();

    setState(() => _isLoading = true);
    final routeService = Provider.of<RouteService>(context, listen: false);
    
    // Search with proximity if available
    final places = await routeService.searchPlaces(category, proximity: location);
    
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _nearbyResults = places; // Store for list view
      
      _markers.removeWhere((m) {
        if (m.key is ValueKey<String>) {
             return (m.key as ValueKey<String>).value.startsWith('nearby_');
        }
        return false;
      });
      for (var place in places) {
        _markers.add(Marker(
          key: ValueKey('nearby_${place.id}'),
          point: place.location,
          width: 30,
          height: 30,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedPlace = place;
                // Don't hide route sheet completely if we want to show list? 
                // Alternatively, just show details
                _showRouteSheet = false; 
              });
            },
            child: const Icon(Icons.location_on, color: Colors.orange, size: 30),
          ),
        ));
      }
    });
    
    // Only move camera if we are NOT navigating and this was a manual triggered search (no location passed implied manual/initial)
    if (!_isNavigating && location == null && places.isNotEmpty) {
      _mapController.move(places.first.location, 13.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fleetService = Provider.of<FleetService>(context);

    return Scaffold(
      body: Stack(
        children: [
          // Map Layer
          RouteMap(
            tileUrl: _currentLayerUrl,
            markers: [
              ..._markers,
              ...fleetService.activeVehicles.map((v) => Marker(
                    key: ValueKey(v.id),
                    point: v.position,
                    width: 24,
                    height: 24,
                    child: const Icon(Icons.directions_car, color: Colors.blue, size: 24),
                  )),
            ],
            polylines: _polylines,
            mapController: _mapController,
            onTap: (tapPosition, latLng) {
               // Simple tap
            },
          ),
          
          // Navigation Overlay
          if (_isNavigating) ...[
             // Replaces old overlay with new detailed list
             NavigationInstructionsList(
               instructions: const [
                 "Turn right onto Market St", 
                 "Continue for 2 miles", 
                 "Merge onto Highway 101"
               ],
               onRecenter: () {
                 if (_currentVehiclePosition != null) {
                    _mapController.move(_currentVehiclePosition!, 18.0);
                 }
               },
             ),
             /* 
            NavigationOverlay(
              instruction: "Turn right onto Highway 101",
              distance: "2.5 miles",
              onExit: _stopNavigation,
            ),
            */
            // Nearby Chips
            Positioned(
              bottom: 100, // Moved to bottom to avoid overlap with instructions
              left: 0,
              right: 0,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildNearbyChip(Icons.local_gas_station, 'Petrol'),
                    const SizedBox(width: 8),
                    _buildNearbyChip(Icons.restaurant, 'Restaurants'),
                    const SizedBox(width: 8),
                    _buildNearbyChip(Icons.local_cafe, 'Coffee'),
                    const SizedBox(width: 8),
                    _buildNearbyChip(Icons.hotel, 'Rest Stops'),
                  ],
                ),
              ),
            ),
            // Re-center Button
            Positioned(
              bottom: 30,
              right: 16,
              child: FloatingActionButton(
                heroTag: 'recenter',
                backgroundColor: Colors.white,
                onPressed: () {
                   if (_currentVehiclePosition != null) {
                      _mapController.move(_currentVehiclePosition!, 18.0);
                   } else {
                     ScaffoldMessenger.of(context).showSnackBar(
                       const SnackBar(content: Text('Vehicle position not available')),
                     );
                   }
                },
                child: const Icon(Icons.center_focus_strong, color: Colors.blue),
              ),
            ),
          ],

          // Search & Controls (When NOT Navigating)
          if (!_isNavigating) ...[
            // Top Search Bar
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              left: 16,
              right: 16,
              child: Card(
                color: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSearchField(context, 'Start Location', Icons.my_location, _originController, _originFieldKey),
                    const Divider(height: 1, color: Colors.grey),
                    _buildSearchField(context, 'Destination', Icons.location_on, _destController, _destFieldKey),
                  ],
                ),
              ),
            ),

            // Map Controls
            Positioned(
              top: 180,
              right: 16,
              child: Column(
                children: [
                   // ... existing controls ...
                   FloatingActionButton.small(
                    heroTag: 'zoom_in',
                    onPressed: () {
                         final currentZoom = _mapController.camera.zoom;
                         _mapController.move(_mapController.camera.center, currentZoom + 1);
                    },
                    child: const Icon(Icons.add),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'zoom_out',
                    onPressed: () {
                         final currentZoom = _mapController.camera.zoom;
                         _mapController.move(_mapController.camera.center, currentZoom - 1);
                    },
                    child: const Icon(Icons.remove),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'map_type',
                    onPressed: _toggleMapLayer,
                    child: const Icon(Icons.layers),
                  ),
                  const SizedBox(height: 8),
                  FloatingActionButton.small(
                    heroTag: 'my_location',
                    onPressed: _moveToCurrentLocation,
                    child: const Icon(Icons.my_location),
                  ),
                ],
              ),
            ),

            // Persistent Nearby Chips (When not navigating)
            Positioned(
              top: 130, // Below search bar
              left: 0,
              right: 0,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildNearbyChip(Icons.restaurant, 'Restaurants'),
                    const SizedBox(width: 8),
                    _buildNearbyChip(Icons.hotel, 'Hotels'),
                    const SizedBox(width: 8),
                    _buildNearbyChip(Icons.local_gas_station, 'Gas'),
                    const SizedBox(width: 8),
                    _buildNearbyChip(Icons.shopping_cart, 'Groceries'),
                  ],
                ),
              ),
            ),

            // Place Details Sheet
            if (_selectedPlace != null && !_showRouteSheet)
              PlaceDetailsSheet(
                place: _selectedPlace!,
                onDirections: () {
                  setState(() {
                    _showRouteSheet = true;
                    // _selectedPlace = null; // Keep it selected or clear it? Google Maps keeps it.
                  });
                  _calculateRoute();
                },
                onClose: () {
                  setState(() {
                    _selectedPlace = null;
                    _destController.clear();
                    _markers.removeWhere((m) {
                      if (m.key is ValueKey<String>) {
                         return (m.key as ValueKey<String>).value == 'dest';
                      }
                      return false;
                    });
                  });
                },
              ),

            // Route Calculation Sheet
            if (_showRouteSheet)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildModeChip('Fastest', '1h 15m', Icons.timer),
                          _buildModeChip('Eco', '1h 25m', Icons.eco),
                          _buildModeChip('Safe', '1h 30m', Icons.shield),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : _startNavigation,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text(
                                'START NAVIGATION',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Nearby Results List
              if (_activeSearchCategory != null && _nearbyResults.isNotEmpty)
                Positioned(
                  bottom: _showRouteSheet ? 200 : 20, // Adjust position based on other sheets
                  left: 0,
                  right: 0,
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _nearbyResults.length,
                    itemBuilder: (context, index) {
                      final place = _nearbyResults[index];
                      return Container(
                        width: 280,
                        margin: const EdgeInsets.only(right: 12),
                        child: Card(
                           elevation: 4,
                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                           child: InkWell(
                             onTap: () {
                                _mapController.move(place.location, 15.0);
                                setState(() {
                                  _selectedPlace = place;
                                  // _activeSearchCategory = null; // Do we close list on select? Maybe not.
                                });
                             },
                             child: Padding(
                               padding: const EdgeInsets.all(12),
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   Row(
                                     children: [
                                       Expanded(
                                         child: Text(
                                           place.name, 
                                           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                           maxLines: 1,
                                           overflow: TextOverflow.ellipsis,
                                         ),
                                       ),
                                       const SizedBox(width: 8),
                                       Container(
                                         padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                         decoration: BoxDecoration(
                                            color: Colors.green.shade100,
                                            borderRadius: BorderRadius.circular(4)
                                         ),
                                         child: const Text('OPEN', style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)),
                                       ),
                                     ],
                                   ),
                                   const SizedBox(height: 4),
                                   Text(place.address, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                   const Spacer(),
                                   Row(
                                     children: [
                                        Icon(Icons.star, size: 16, color: Colors.amber[700]),
                                        const SizedBox(width: 4),
                                        Text('4.5', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[800])),
                                        const SizedBox(width: 4),
                                        const Text('(120)', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                        const Spacer(),
                                        const Icon(Icons.directions_car, size: 16, color: Colors.blue),
                                        const SizedBox(width: 4),
                                        const Text('5 min', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                                     ],
                                   ),
                                 ],
                               ),
                             ),
                           ),
                        ),
                      );
                    },
                  ),
                ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context, String hint, IconData icon, TextEditingController controller, Key key) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Autocomplete<Place>(
          key: key,
          optionsBuilder: (TextEditingValue textEditingValue) async {
            if (textEditingValue.text == '') {
              return const Iterable<Place>.empty();
            }
            final routeService = Provider.of<RouteService>(context, listen: false);
            return await routeService.searchPlaces(textEditingValue.text);
          },
          displayStringForOption: (Place option) => option.name,
          onSelected: (Place selection) {
            controller.text = selection.name;
            setState(() {
              if (hint.contains('Start')) {
                 _origin = selection.location;
                 
                 // Update origin marker
                  _markers.removeWhere((m) {
                      if (m.key is ValueKey<String>) {
                         return (m.key as ValueKey<String>).value == 'origin';
                      }
                      return false;
                  });
                  _markers.add(Marker(
                    key: const ValueKey('origin'),
                    point: selection.location,
                    width: 30,
                    height: 30,
                    child: const Icon(Icons.location_on, color: Colors.blue, size: 30),
                  ));
                  
                  _mapController.move(selection.location, 15.0);
                  
                  if (_destination != null) _calculateRoute();
                 
              } else {
                _destination = selection.location;
                // If we select a generic destination, _selectedPlace is usually for "details".
                // Logic kept from before:
                _selectedPlace = selection; 
                _showRouteSheet = false;
                
                _markers.removeWhere((m) {
                  if (m.key is ValueKey<String>) {
                     return (m.key as ValueKey<String>).value == 'dest';
                  }
                  return false;
                });
                _markers.add(Marker(
                    key: const ValueKey('dest'),
                    point: selection.location,
                    width: 30,
                    height: 30,
                    child: const Icon(Icons.location_on, color: Colors.red, size: 30) // Changed to blue so it doesn't look like dest
                ));
                _mapController.move(selection.location, 15.0);
                
                if (_origin != null) _calculateRoute();
              }
            });
          },
          fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
            if (controller.text.isNotEmpty && textEditingController.text.isEmpty) {
               textEditingController.text = controller.text;
            }
            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: Colors.grey.shade600),
                prefixIcon: Icon(icon, color: Colors.grey),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onSubmitted: (value) {
                // Handle manual entry if needed
              },
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4.0,
                color: Colors.white,
                child: SizedBox(
                  width: constraints.maxWidth,
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Place option = options.elementAt(index);
                      return ListTile(
                        leading: const Icon(Icons.location_on, color: Colors.grey),
                        title: Text(option.name, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                        subtitle: Text(option.address, style: TextStyle(color: Colors.grey[600])),
                        onTap: () => onSelected(option),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildNearbyChip(IconData icon, String label) {
    final isActive = _activeSearchCategory == label;
    return GestureDetector(
      onTap: () {
        setState(() {
           if (_activeSearchCategory == label) {
             _activeSearchCategory = null;
             _nearbyResults.clear();
             _markers.removeWhere((m) {
                if (m.key is ValueKey<String>) {
                     return (m.key as ValueKey<String>).value.startsWith('nearby_');
                }
                return false;
             });
           } else {
             _activeSearchCategory = label;
             // Initial search immediately
             if (_currentVehiclePosition != null || _origin != null) {
                _searchNearby(label, location: _currentVehiclePosition ?? _origin);
             } else {
                _searchNearby(label); // Fallback to viewport or default
             }
           }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isActive ? Colors.white : Colors.black87),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontWeight: FontWeight.w500, color: isActive ? Colors.white : Colors.black87)),
          ],
        ),
      ),
    );
  }

  Widget _buildModeChip(String label, String time, IconData icon) {
    final isSelected = _selectedMode == label;
    final color = isSelected ? AppColors.primary : Colors.grey.shade200;
    final textColor = isSelected ? Colors.white : Colors.black87;

    return GestureDetector(
      onTap: () => setState(() => _selectedMode = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
            Text(time, style: TextStyle(color: textColor.withValues(alpha: 0.8), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
