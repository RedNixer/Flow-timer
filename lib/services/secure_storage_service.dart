import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Secure storage service for sensitive data like tokens
/// Uses encrypted storage on both Android and iOS
class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );
  
  // Storage keys
  static const String _authTokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  
  /// Save auth token securely
  static Future<void> saveAuthToken(String token) async {
    try {
      await _storage.write(key: _authTokenKey, value: token);
    } catch (e) {
      debugPrint('Error saving auth token: $e');
    }
  }
  
  /// Get auth token
  static Future<String?> getAuthToken() async {
    try {
      return await _storage.read(key: _authTokenKey);
    } catch (e) {
      debugPrint('Error getting auth token: $e');
      return null;
    }
  }
  
  /// Save refresh token securely
  static Future<void> saveRefreshToken(String token) async {
    try {
      await _storage.write(key: _refreshTokenKey, value: token);
    } catch (e) {
      debugPrint('Error saving refresh token: $e');
    }
  }
  
  /// Get refresh token
  static Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: _refreshTokenKey);
    } catch (e) {
      debugPrint('Error getting refresh token: $e');
      return null;
    }
  }
  
  /// Save user ID
  static Future<void> saveUserId(String id) async {
    try {
      await _storage.write(key: _userIdKey, value: id);
    } catch (e) {
      debugPrint('Error saving user ID: $e');
    }
  }
  
  /// Get user ID
  static Future<String?> getUserId() async {
    try {
      return await _storage.read(key: _userIdKey);
    } catch (e) {
      debugPrint('Error getting user ID: $e');
      return null;
    }
  }
  
  /// Clear all auth data (on logout)
  static Future<void> clearAuthData() async {
    try {
      await _storage.delete(key: _authTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _userIdKey);
    } catch (e) {
      debugPrint('Error clearing auth data: $e');
    }
  }
  
  /// Clear all stored data
  static Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      debugPrint('Error clearing all storage: $e');
    }
  }
  
  /// Check if user has valid tokens
  static Future<bool> hasAuthToken() async {
    try {
      final token = await getAuthToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking auth token: $e');
      return false;
    }
  }

  // Onboarding key (using SharedPreferences for better iOS compatibility)
  static const String _onboardingPrefsKey = 'onboarding_completed';

  /// Save onboarding completed flag (uses SharedPreferences for reliability on iOS)
  static Future<void> saveOnboardingCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingPrefsKey, true);
      debugPrint('Onboarding flag saved successfully');
    } catch (e) {
      debugPrint('Error saving onboarding flag: $e');
    }
  }

  /// Check if onboarding is completed (uses SharedPreferences for reliability on iOS)
  static Future<bool> isOnboardingCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final completed = prefs.getBool(_onboardingPrefsKey) ?? false;
      debugPrint('Onboarding completed check: $completed');
      return completed;
    } catch (e) {
      debugPrint('Error checking onboarding: $e');
      return false;
    }
  }

  /// Reset onboarding flag (for testing)
  static Future<void> resetOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_onboardingPrefsKey);
      // Also try to remove from secure storage (legacy)
      await _storage.delete(key: 'onboarding_completed');
    } catch (e) {
      debugPrint('Error resetting onboarding: $e');
    }
  }
}

