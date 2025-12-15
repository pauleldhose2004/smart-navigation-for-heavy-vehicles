import 'package:flutter/material.dart';

import '../constants.dart';

class NavigationOverlay extends StatelessWidget {
  final String instruction;
  final String distance;
  final VoidCallback onExit;

  const NavigationOverlay({
    super.key,
    required this.instruction,
    required this.distance,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Top Instruction Card
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 16,
          right: 16,
          child: Card(
            color: AppColors.primary,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.turn_right, color: Colors.white, size: 48),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          instruction,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          distance,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Bottom Exit Button
        Positioned(
          bottom: 32,
          left: 16,
          child: FloatingActionButton.extended(
            onPressed: onExit,
            backgroundColor: Colors.red,
            icon: const Icon(Icons.close),
            label: const Text('EXIT'),
          ),
        ),
      ],
    );
  }
}
