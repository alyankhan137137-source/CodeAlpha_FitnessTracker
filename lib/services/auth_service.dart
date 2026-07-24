import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isInitialized = false;
  String? _userEmail;

  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;
  String? get userEmail => _userEmail;

  AuthService() {
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _userEmail = prefs.getString('userEmail');
    _isInitialized = true;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    // Simulating a backend call
    await Future.delayed(const Duration(seconds: 1));
    
    // Accept specific test credentials or any valid-looking input for demo
    if ((email == 'alyankhan@gmail.com' && password == '123456') ||
        (email.isNotEmpty && password.length >= 6)) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userEmail', email);
      
      _isLoggedIn = true;
      _userEmail = email;
      notifyListeners();
      return null; // Success
    }
    return 'Invalid email or password';
  }

  Future<String?> signUp(String email, String password) async {
    // Simulating a backend call
    await Future.delayed(const Duration(seconds: 1));
    
    if (email.isNotEmpty && password.length >= 4) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userEmail', email);
      
      _isLoggedIn = true;
      _userEmail = email;
      notifyListeners();
      return null; // Success
    }
    return 'Registration failed. Use a valid email and 4+ char password.';
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('userEmail');
    
    _isLoggedIn = false;
    _userEmail = null;
    notifyListeners();
  }
}
