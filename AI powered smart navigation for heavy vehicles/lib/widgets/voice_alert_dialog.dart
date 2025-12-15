import 'package:flutter/material.dart';

class VoiceAlertDialog extends StatelessWidget {
  final String message;

  const VoiceAlertDialog({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.red.shade50,
      title: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.red, size: 32),
          const SizedBox(width: 8),
          const Text('Alert', style: TextStyle(color: Colors.red)),
        ],
      ),
      content: Text(
        message,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Dismiss', style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}
