import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/hazard_report.dart';

class HazardService extends ChangeNotifier {
  List<HazardReport> _hazards = [];

  List<HazardReport> get hazards => _hazards;

  HazardService() {
    _loadMockHazards();
  }

  void _loadMockHazards() {
    _hazards = [
      HazardReport(
        id: '1',
        location: const LatLng(37.78, -122.42),
        type: HazardType.roadWork,
        description: 'Road construction on Market St',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        reportedBy: 'System',
      ),
      HazardReport(
        id: '2',
        location: const LatLng(37.76, -122.43),
        type: HazardType.accident,
        description: 'Minor accident, right lane blocked',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        reportedBy: 'User123',
      ),
    ];
    notifyListeners();
  }

  void reportHazard(HazardReport report) {
    _hazards.add(report);
    notifyListeners();
    // TODO: Send to backend
  }
}
