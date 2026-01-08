import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/stat.dart';

/// Custom exceptions for better error handling
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;

  ApiException(this.message, {this.statusCode, this.errorCode});

  @override
  String toString() => message;

  bool get isNetworkError => errorCode == 'network_error';
  bool get isAuthError => statusCode == 401;
  bool get isServerError => statusCode != null && statusCode! >= 500;
}

class NetworkException extends ApiException {
  NetworkException([String message = 'Connessione non disponibile'])
      : super(message, errorCode: 'network_error');
}

class AuthException extends ApiException {
  AuthException(
      [String message = 'Sessione scaduta, effettua nuovamente il login'])
      : super(message, statusCode: 401, errorCode: 'auth_error');
}

class ServerException extends ApiException {
  ServerException([String message = 'Errore del server, riprova più tardi'])
      : super(message, statusCode: 500, errorCode: 'server_error');
}

class ApiService {
  static const String baseUrl = 'https://timerinfo.it/api';
  static const Duration timeout = Duration(seconds: 15);

  /// Generic request wrapper with error handling
  Future<http.Response> _makeRequest({
    required String method,
    required String endpoint,
    Map<String, String>? headers,
    Object? body,
  }) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final requestHeaders = {
      'Content-Type': 'application/json',
      ...?headers,
    };

    try {
      http.Response response;

      switch (method) {
        case 'GET':
          response =
              await http.get(url, headers: requestHeaders).timeout(timeout);
          break;
        case 'POST':
          response = await http
              .post(url, headers: requestHeaders, body: body)
              .timeout(timeout);
          break;
        case 'DELETE':
          response = await http
              .delete(url, headers: requestHeaders, body: body)
              .timeout(timeout);
          break;
        default:
          throw ApiException('Metodo HTTP non supportato');
      }

      return response;
    } on SocketException {
      throw NetworkException();
    } on TimeoutException {
      throw NetworkException('Timeout di connessione');
    } on http.ClientException {
      throw NetworkException('Errore di rete');
    }
  }

  /// Parse response with error handling
  Map<String, dynamic> _parseResponse(http.Response response,
      {int expectedStatus = 200}) {
    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == expectedStatus) {
        return data;
      }

      // Handle specific error codes
      if (response.statusCode == 401) {
        throw AuthException(data['error'] ?? 'Sessione scaduta');
      }

      if (response.statusCode >= 500) {
        throw ServerException(data['error'] ?? 'Errore del server');
      }

      throw ApiException(
        data['error'] ?? 'Errore sconosciuto',
        statusCode: response.statusCode,
      );
    } on FormatException {
      throw ApiException('Risposta non valida dal server');
    }
  }

  // ============ AUTH ============

  /// Refresh access token using refresh token
  Future<Map<String, dynamic>> refreshAccessToken(String refreshToken) async {
    final response = await _makeRequest(
      method: 'POST',
      endpoint: '/auth/refresh.php',
      body: jsonEncode({'refresh_token': refreshToken}),
    );
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String username, {
    String? firstName,
    String? lastName,
  }) async {
    final body = <String, dynamic>{
      'email': email,
      'password': password,
      'username': username,
    };
    if (firstName != null && firstName.isNotEmpty) {
      body['first_name'] = firstName;
    }
    if (lastName != null && lastName.isNotEmpty) {
      body['last_name'] = lastName;
    }

    final response = await _makeRequest(
      method: 'POST',
      endpoint: '/auth/register.php',
      body: jsonEncode(body),
    );

    return _parseResponse(response, expectedStatus: 201);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _makeRequest(
      method: 'POST',
      endpoint: '/auth/login.php',
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    return _parseResponse(response);
  }

  Future<User> getMe(String token) async {
    final response = await _makeRequest(
      method: 'GET',
      endpoint: '/auth/me.php',
      headers: {'Authorization': 'Bearer $token'},
    );

    final data = _parseResponse(response);
    return User.fromJson(data['user']);
  }

  // ============ STATS ============

  Future<Map<String, dynamic>> syncStats(String token, List<Stat> stats) async {
    final statsJson = stats
        .map((s) => {
              'workout_title': s.workoutTitle ?? '',
              'workout_type': s.workoutType,
              'duration_seconds': s.durationSeconds,
              'rounds_completed': s.roundsCompleted ?? 0,
              'completed_at': s.date.toIso8601String(),
            })
        .toList();

    final response = await _makeRequest(
      method: 'POST',
      endpoint: '/stats/sync.php',
      headers: {'Authorization': 'Bearer $token'},
      body: jsonEncode({'stats': statsJson}),
    );

    return _parseResponse(response);
  }

  Future<List<Stat>> getStats(String token,
      {int limit = 100, int offset = 0}) async {
    final response = await _makeRequest(
      method: 'GET',
      endpoint: '/stats/get.php?limit=$limit&offset=$offset',
      headers: {'Authorization': 'Bearer $token'},
    );

    final data = _parseResponse(response);
    final statsList = data['stats'] as List;

    return statsList
        .map((json) => Stat(
              date: DateTime.parse(json['completed_at'] as String),
              workoutTitle: json['workout_title'] as String?,
              workoutType: json['workout_type'] as String,
              durationSeconds: json['duration_seconds'] as int,
              roundsCompleted: json['rounds_completed'] as int?,
            ))
        .toList();
  }

  // ============ PREMIUM ============

  Future<Map<String, dynamic>> verifyPurchase(
      String token, String purchaseToken, String productId) async {
    final response = await _makeRequest(
      method: 'POST',
      endpoint: '/premium/verify.php',
      headers: {'Authorization': 'Bearer $token'},
      body: jsonEncode({
        'purchase_token': purchaseToken,
        'product_id': productId,
      }),
    );

    return _parseResponse(response);
  }

  // ============ TEAMS ============

  Future<Map<String, dynamic>> checkTeamInvite(String email) async {
    final response = await _makeRequest(
      method: 'POST',
      endpoint: '/teams/check-invite.php',
      body: jsonEncode({'email': email}),
    );

    return _parseResponse(response);
  }

  Future<List<Map<String, dynamic>>> getTeamWorkouts(int teamId,
      {String? token}) async {
    final response = await _makeRequest(
      method: 'GET',
      endpoint: '/teams/workouts.php?team_id=$teamId',
      headers: token != null ? {'Authorization': 'Bearer $token'} : null,
    );

    final data = _parseResponse(response);

    // Check if user was removed from team
    if (data['removed'] == true) {
      throw ApiException('Removed from team', errorCode: 'team_removed');
    }

    return List<Map<String, dynamic>>.from(data['workouts'] ?? []);
  }

  Future<Map<String, dynamic>?> getTeamInfo(int teamId) async {
    try {
      final response = await _makeRequest(
        method: 'GET',
        endpoint: '/teams/info.php?team_id=$teamId',
      );
      return _parseResponse(response);
    } catch (e) {
      return null;
    }
  }

  // ============ PASSWORD RESET ============

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final response = await _makeRequest(
      method: 'POST',
      endpoint: '/auth/forgot-password.php',
      body: jsonEncode({'email': email, 'user_type': 'user'}),
    );
    return _parseResponse(response);
  }

  Future<Map<String, dynamic>> resetPassword(
      String email, String code, String newPassword) async {
    final response = await _makeRequest(
      method: 'POST',
      endpoint: '/auth/reset-password.php',
      body: jsonEncode({
        'email': email,
        'code': code,
        'new_password': newPassword,
        'user_type': 'user'
      }),
    );
    return _parseResponse(response);
  }

  // ============ ACCOUNT MANAGEMENT (GDPR) ============

  /// Request OTP for account deletion
  Future<Map<String, dynamic>> requestDeleteOtp(String token) async {
    final response = await _makeRequest(
      method: 'POST',
      endpoint: '/account/request-delete-otp.php',
      headers: {'Authorization': 'Bearer $token'},
    );
    return _parseResponse(response);
  }

  /// Delete user account permanently with OTP verification (GDPR compliance)
  Future<Map<String, dynamic>> deleteAccount(String token, String otp) async {
    final response = await _makeRequest(
      method: 'DELETE',
      endpoint: '/account/delete.php',
      headers: {
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'otp': otp}),
    );
    return _parseResponse(response);
  }

  /// Export all user data (GDPR data portability)
  Future<Map<String, dynamic>> exportUserData(String token) async {
    final response = await _makeRequest(
      method: 'GET',
      endpoint: '/account/export.php',
      headers: {'Authorization': 'Bearer $token'},
    );
    return _parseResponse(response);
  }
}
