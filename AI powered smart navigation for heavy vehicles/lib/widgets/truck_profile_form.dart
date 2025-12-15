import 'package:flutter/material.dart';
import '../models/truck_profile.dart';

class TruckProfileForm extends StatefulWidget {
  final TruckProfile? initialProfile;
  final Function(TruckProfile) onSave;

  const TruckProfileForm({
    super.key,
    this.initialProfile,
    required this.onSave,
  });

  @override
  State<TruckProfileForm> createState() => _TruckProfileFormState();
}

class _TruckProfileFormState extends State<TruckProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _heightController;
  late TextEditingController _widthController;
  late TextEditingController _lengthController;
  late TextEditingController _weightController;
  late TextEditingController _licensePlateController;
  String _truckType = 'General';

  @override
  void initState() {
    super.initState();
    _heightController = TextEditingController(text: widget.initialProfile?.height.toString() ?? '');
    _widthController = TextEditingController(text: widget.initialProfile?.width.toString() ?? '');
    _lengthController = TextEditingController(text: widget.initialProfile?.length.toString() ?? '');
    _weightController = TextEditingController(text: widget.initialProfile?.weight.toString() ?? '');
    _licensePlateController = TextEditingController(text: widget.initialProfile?.licensePlate ?? '');
    _truckType = widget.initialProfile?.truckType ?? 'General';
  }

  @override
  void dispose() {
    _heightController.dispose();
    _widthController.dispose();
    _lengthController.dispose();
    _weightController.dispose();
    _licensePlateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _licensePlateController,
            decoration: const InputDecoration(labelText: 'License Plate'),
            validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _truckType,
            decoration: const InputDecoration(labelText: 'Truck Type'),
            items: ['General', 'Flatbed', 'Tanker', 'Refrigerated']
                .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                .toList(),
            onChanged: (value) => setState(() => _truckType = value!),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _heightController,
                  decoration: const InputDecoration(labelText: 'Height (m)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => double.tryParse(value ?? '') == null ? 'Invalid' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _widthController,
                  decoration: const InputDecoration(labelText: 'Width (m)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => double.tryParse(value ?? '') == null ? 'Invalid' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _lengthController,
                  decoration: const InputDecoration(labelText: 'Length (m)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => double.tryParse(value ?? '') == null ? 'Invalid' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _weightController,
                  decoration: const InputDecoration(labelText: 'Weight (kg)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => double.tryParse(value ?? '') == null ? 'Invalid' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final profile = TruckProfile(
                  height: double.parse(_heightController.text),
                  width: double.parse(_widthController.text),
                  length: double.parse(_lengthController.text),
                  weight: double.parse(_weightController.text),
                  licensePlate: _licensePlateController.text,
                  truckType: _truckType,
                );
                widget.onSave(profile);
              }
            },
            child: const Text('Save Profile'),
          ),
        ],
      ),
    );
  }
}
