import 'package:flutter/material.dart';
import '../models/hazard_report.dart';

class HazardReportDialog extends StatefulWidget {
  final Function(HazardType, String) onReport;

  const HazardReportDialog({super.key, required this.onReport});

  @override
  State<HazardReportDialog> createState() => _HazardReportDialogState();
}

class _HazardReportDialogState extends State<HazardReportDialog> {
  HazardType _selectedType = HazardType.other;
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report Hazard'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<HazardType>(
            value: _selectedType,
            items: HazardType.values.map((type) {
              return DropdownMenuItem(
                value: type,
                child: Text(type.toString().split('.').last),
              );
            }).toList(),
            onChanged: (value) => setState(() => _selectedType = value!),
            decoration: const InputDecoration(labelText: 'Type'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onReport(_selectedType, _descriptionController.text);
            Navigator.pop(context);
          },
          child: const Text('Report'),
        ),
      ],
    );
  }
}
