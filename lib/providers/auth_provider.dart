import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  static const String _pinKey = 'user_pin';
  static const String _firstLaunchKey = 'first_launch';
  bool _isAuthenticated = false;
  String? _savedPin;

  bool get isAuthenticated => _isAuthenticated;
  String? get savedPin => _savedPin;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _savedPin = prefs.getString(_pinKey);
    notifyListeners();
  }

  Future<bool> hasPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_pinKey);
  }

  Future<bool> isFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_firstLaunchKey) ?? true;
  }

  Future<void> setFirstLaunch(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_firstLaunchKey, value);
  }

  Future<bool> savePin(String pin) async {
    if (pin.length < 4) {
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
    _savedPin = pin;
    await prefs.setBool(_firstLaunchKey, false);
    notifyListeners();
    return true;
  }

  Future<bool> verifyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString(_pinKey);
    if (savedPin == null) return false;
    
    if (savedPin == pin) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> changePin(String oldPin, String newPin) async {
    if (newPin.length < 4) {
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString(_pinKey);
    
    if (savedPin != oldPin) {
      return false;
    }
    
    await prefs.setString(_pinKey, newPin);
    _savedPin = newPin;
    notifyListeners();
    return true;
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }
}
