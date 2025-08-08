import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unistudy_mobile/core/constants/api_constants.dart';
import 'package:unistudy_mobile/models/user.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  final SharedPreferences _prefs;
  static AuthService? _instance;

  AuthService._(this._prefs);

  // Factory constructor to create an instance
  static Future<AuthService> create() async {
    if (_instance == null) {
      final prefs = await SharedPreferences.getInstance();
      _instance = AuthService._(prefs);
    }
    return _instance!;
  }

  // Static method to create a temporary instance
  static AuthService empty() {
    // Create a temporary instance with a mock SharedPreferences
    // This is only used for temporary provider creation
    return AuthService._(MockSharedPreferences());
  }

  // Get stored token
  String? get token => _prefs.getString(_tokenKey);

  // Check if user is logged in
  bool get isLoggedIn => token != null;

  // Register a new user
  Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String major,
    required int currentYear,
    String role = 'student',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
          'major': major,
          'currentYear': currentYear,
          'role': role,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return data;
      } else {
        // Extract error message from response
        final errorMessage = data['message'] ?? 'Registration failed';
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Registration failed: $e');
    }
  }

  // Login user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Store token
        await _prefs.setString(_tokenKey, data['data']['token']);
        return data;
      } else {
        throw Exception(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  // Get current user profile
  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final token = _prefs.getString(_tokenKey);

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/auth/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Failed to get user profile');
      }
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  // Update user profile
  Future<Map<String, dynamic>> updateProfile({
    String? firstName,
    String? lastName,
    String? major,
    int? currentYear,
  }) async {
    try {
      final token = _prefs.getString(_tokenKey);

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/api/auth/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          if (firstName != null) 'firstName': firstName,
          if (lastName != null) 'lastName': lastName,
          if (major != null) 'major': major,
          if (currentYear != null) 'currentYear': currentYear,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  // Update password
  Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final token = _prefs.getString(_tokenKey);

      if (token == null) {
        throw Exception('No token found');
      }

      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/api/auth/password'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Failed to update password');
      }
    } catch (e) {
      throw Exception('Failed to update password: $e');
    }
  }

  // Logout user
  Future<void> logout() async {
    try {
      final token = _prefs.getString(_tokenKey);

      if (token != null) {
        await http.post(
          Uri.parse('${ApiConstants.baseUrl}/api/auth/logout'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );
      }

      // Clear token from storage
      await _prefs.remove(_tokenKey);
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  // Initialize user session
  Future<User?> initializeUserSession() async {
    try {
      if (!isLoggedIn) return null;

      final userData = await getCurrentUser();
      return User.fromJson(userData['data']);
    } catch (e) {
      // If there's an error, clear the token and return null
      await _prefs.remove(_tokenKey);
      return null;
    }
  }

  // Add authorization header to requests
  Map<String, String> getAuthHeaders() {
    final token = _prefs.getString(_tokenKey);
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // Get a real instance synchronously
  static AuthService getSync() {
    if (_instance != null) {
      print('Returning existing AuthService instance. Token: ${_instance!.token != null ? 'exists' : 'null'}');
      return _instance!;
    }
    
    // Create a temporary instance using MockSharedPreferences
    print('Creating temporary AuthService. Warning: Token may not be available yet.');
    return AuthService._(MockSharedPreferences());
  }
}

// Mock SharedPreferences class for temporary use
class MockSharedPreferences implements SharedPreferences {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
} 