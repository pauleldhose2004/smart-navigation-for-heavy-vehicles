import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/truck_profile_form.dart';
import '../services/profile_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Truck Profile'),
      body: Consumer<ProfileService>(
        builder: (context, profileService, child) {
          if (profileService.currentProfile == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: TruckProfileForm(
              initialProfile: profileService.currentProfile,
              onSave: (newProfile) {
                profileService.saveProfile(newProfile);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile Saved')),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
