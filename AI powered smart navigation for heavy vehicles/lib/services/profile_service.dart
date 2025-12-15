import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/truck_profile.dart';
import '../constants.dart';

class ProfileService extends ChangeNotifier {
  TruckProfile? _currentProfile;

  TruckProfile? get currentProfile => _currentProfile;

  ProfileService() {
    loadProfile();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? profileJson = prefs.getString('truck_profile');
    if (profileJson != null) {
      _currentProfile = TruckProfile.fromJson(jsonDecode(profileJson));
    } else {
      // Default profile
      _currentProfile = TruckProfile(
        height: AppConstants.defaultHeight,
        width: AppConstants.defaultWidth,
        length: AppConstants.defaultLength,
        weight: AppConstants.defaultWeight,
        licensePlate: '',
        truckType: 'General',
      );
    }
    notifyListeners();
  }

  Future<void> saveProfile(TruckProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('truck_profile', jsonEncode(profile.toJson()));
    _currentProfile = profile;
    notifyListeners();
  }
}
