import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/trip_summary.dart';

class TripSummaryCard extends StatelessWidget {
  final TripSummary trip;

  const TripSummaryCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, y HH:mm');
    final duration = trip.endTime.difference(trip.startTime);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trip on ${dateFormat.format(trip.startTime)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoItem(context, 'Distance', '${trip.distanceKm.toStringAsFixed(1)} km'),
                _buildInfoItem(context, 'Duration', '${duration.inMinutes} min'),
                _buildInfoItem(context, 'Fuel', '${trip.fuelConsumedLiters.toStringAsFixed(1)} L'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
