import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider with ChangeNotifier {
  static const String _profileImageKey = 'user_profile_image';
  String? _profileImagePath;

  String? get profileImagePath => _profileImagePath;

  UserProvider() {
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    _profileImagePath = prefs.getString(_profileImageKey);
    notifyListeners();
  }

  Future<void> setProfileImage(String? imagePath) async {
    final prefs = await SharedPreferences.getInstance();
    if (imagePath != null) {
      await prefs.setString(_profileImageKey, imagePath);
    } else {
      await prefs.remove(_profileImageKey);
    }
    _profileImagePath = imagePath;
    notifyListeners();
  }
}
