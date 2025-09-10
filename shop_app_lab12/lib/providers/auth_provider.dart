import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  User? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null && _token != null;
  int? get userId => _currentUser?.id;

  /// Initialize auth state by checking stored credentials
  Future<void> initializeAuth() async {
    // Set loading without notifying during build
    _isLoading = true;
    
    try {
      // Try to get stored token
      _token = await _secureStorage.read(key: 'auth_token');
      
      if (_token != null) {
        // Try to get user data from SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        final userId = prefs.getInt('user_id');
        final username = prefs.getString('username');
        final email = prefs.getString('user_email');
        final phone = prefs.getString('user_phone');
        final firstname = prefs.getString('user_firstname');
        final lastname = prefs.getString('user_lastname');
        
        if (userId != null && username != null && email != null && 
            phone != null && firstname != null && lastname != null) {
          // Reconstruct user data from stored preferences
          _currentUser = User(
            id: userId,
            username: username,
            email: email,
            phone: phone,
            password: '', // Don't store password
            name: Name(firstname: firstname, lastname: lastname),
            address: Address(
              city: '',
              street: '',
              number: 0,
              zipcode: '',
              geolocation: Geolocation(lat: '', long: ''),
            ),
          );
        }
      }
    } catch (e) {
      _error = 'Failed to initialize authentication: ${e.toString()}';
    } finally {
      _isLoading = false;
      // Notify listeners after initialization is complete
      notifyListeners();
    }
  }

  /// Login with username and password
  Future<bool> login(String username, String password) async {
    _setLoading(true);
    _setError(null);

    try {
      // Step 1: Login to get token
      final loginResponse = await _apiService.login(username, password);
      _token = loginResponse['token'];

      if (_token == null) {
        throw Exception('No token received from login');
      }

      // Step 2: Get all users to find user ID (API limitation workaround)
      final users = await _apiService.getUsers();
      User? matchingUser;

      for (var userData in users) {
        final user = User.fromJson(userData);
        if (user.username == username && user.password == password) {
          matchingUser = user;
          break;
        }
      }

      if (matchingUser == null) {
        throw Exception('User not found after login');
      }

      _currentUser = matchingUser;

      // Step 3: Store credentials securely
      await _storeCredentials();

      notifyListeners();
      return true;

    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout user and clear stored data
  Future<void> logout() async {
    _setLoading(true);
    
    try {
      // Clear in-memory data
      _currentUser = null;
      _token = null;
      _setError(null);

      // Clear stored data
      await _clearStoredCredentials();

      notifyListeners();
    } catch (e) {
      _setError('Failed to logout: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Store credentials in secure storage and shared preferences
  Future<void> _storeCredentials() async {
    if (_token != null && _currentUser != null) {
      // Store token securely
      await _secureStorage.write(key: 'auth_token', value: _token!);
      
      // Store user data in shared preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', _currentUser!.id);
      await prefs.setString('username', _currentUser!.username);
      await prefs.setString('user_email', _currentUser!.email);
      await prefs.setString('user_phone', _currentUser!.phone);
      await prefs.setString('user_firstname', _currentUser!.name.firstname);
      await prefs.setString('user_lastname', _currentUser!.name.lastname);
    }
  }

  /// Clear all stored credentials
  Future<void> _clearStoredCredentials() async {
    // Clear secure storage
    await _secureStorage.delete(key: 'auth_token');
    
    // Clear shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('username');
    await prefs.remove('user_email');
    await prefs.remove('user_phone');
    await prefs.remove('user_firstname');
    await prefs.remove('user_lastname');
  }

  /// Get user display name
  String get userDisplayName {
    if (_currentUser != null) {
      return '${_currentUser!.name.firstname} ${_currentUser!.name.lastname}';
    }
    return 'User';
  }

  /// Get user initials for avatar
  String get userInitials {
    if (_currentUser != null) {
      final firstname = _currentUser!.name.firstname;
      final lastname = _currentUser!.name.lastname;
      return '${firstname.isNotEmpty ? firstname[0] : ''}${lastname.isNotEmpty ? lastname[0] : ''}';
    }
    return 'U';
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _setError(null);
  }
}