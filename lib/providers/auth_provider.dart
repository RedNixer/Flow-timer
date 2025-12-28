import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../services/secure_storage_service.dart';
import '../models/user.dart';

/// Callback for token changes (used by StatsProvider)
typedef TokenChangeCallback = void Function(String? token);

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _lastError;
  
  // Callbacks for other providers
  final List<TokenChangeCallback> _tokenListeners = [];

  User? get user => _user;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _user != null;
  bool get isPremium => _user?.isPremium ?? false;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  /// Register a callback to be notified when token changes
  void addTokenListener(TokenChangeCallback callback) {
    _tokenListeners.add(callback);
    // Immediately notify with current token
    if (_token != null) {
      callback(_token);
    }
  }

  /// Remove a token change callback
  void removeTokenListener(TokenChangeCallback callback) {
    _tokenListeners.remove(callback);
  }

  /// Notify all token listeners
  void _notifyTokenListeners() {
    for (var callback in _tokenListeners) {
      callback(_token);
    }
  }

  /// Load token from storage
  Future<void> loadToken() async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      // Use secure storage for token
      _token = await SecureStorageService.getAuthToken();

      if (_token != null) {
        await refreshUser();
        _notifyTokenListeners();
      }
    } on NetworkException catch (e) {
      debugPrint('Network error loading token: $e');
      // Keep token, user might be offline
      _lastError = e.message;
    } on AuthException {
      // Token is invalid, clear it
      _token = null;
      _user = null;
      await SecureStorageService.clearAuthData();
    } catch (e) {
      debugPrint('Error loading token: $e');
      _lastError = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Login
  Future<void> login(String email, String password) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      final response = await _apiService.login(email, password);
      
      _token = response['token'];
      _user = User.fromJson(response['user']);

      // Save token securely
      await SecureStorageService.saveAuthToken(_token!);
      
      // Also save refresh token if provided
      if (response['refresh_token'] != null) {
        await SecureStorageService.saveRefreshToken(response['refresh_token']);
      }
      
      // Notify listeners (like StatsProvider) about new token
      _notifyTokenListeners();

      _isLoading = false;
      notifyListeners();
    } on NetworkException catch (e) {
      _lastError = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } on ApiException catch (e) {
      _lastError = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } catch (e) {
      _lastError = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Register
  Future<void> register(String email, String password, String username) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      final response = await _apiService.register(email, password, username);
      
      _token = response['token'];
      _user = User.fromJson(response['user']);

      // Save token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      
      // Notify listeners about new token
      _notifyTokenListeners();

      _isLoading = false;
      notifyListeners();
    } on NetworkException catch (e) {
      _lastError = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } on ApiException catch (e) {
      _lastError = e.message;
      _isLoading = false;
      notifyListeners();
      rethrow;
    } catch (e) {
      _lastError = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Logout
  Future<void> logout() async {
    _token = null;
    _user = null;
    _lastError = null;

    // Clear secure storage
    await SecureStorageService.clearAuthData();

    // Notify listeners that token is gone
    _notifyTokenListeners();

    notifyListeners();
  }

  /// Refresh user data from server
  Future<void> refreshUser() async {
    if (_token == null) return;

    try {
      _user = await _apiService.getMe(_token!);
      notifyListeners();
    } on AuthException {
      // Token is invalid
      await logout();
    } on NetworkException {
      // Offline, keep cached user
      debugPrint('Offline, using cached user data');
    } catch (e) {
      debugPrint('Error refreshing user: $e');
    }
  }
}
