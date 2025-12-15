import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/trip_summary_card.dart';
import '../models/trip_summary.dart';

class TripHistoryScreen extends StatelessWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock data
    final trips = [
      TripSummary(
        id: '1',
        startLocation: const LatLng(0, 0),
        endLocation: const LatLng(0, 0),
        startTime: DateTime.now().subtract(const Duration(days: 1)),
        endTime: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
        distanceKm: 150.5,
        fuelConsumedLiters: 45.2,
      ),
      TripSummary(
        id: '2',
        startLocation: const LatLng(0, 0),
        endLocation: const LatLng(0, 0),
        startTime: DateTime.now().subtract(const Duration(days: 3)),
        endTime: DateTime.now().subtract(const Duration(days: 3, hours: 4)),
        distanceKm: 320.0,
        fuelConsumedLiters: 98.5,
      ),
    ];

    return Scaffold(
      appBar: const CustomAppBar(title: 'Trip History'),
      body: ListView.builder(
        itemCount: trips.length,
        itemBuilder: (context, index) {
          return TripSummaryCard(trip: trips[index]);
        },
      ),
    );
  }
}
