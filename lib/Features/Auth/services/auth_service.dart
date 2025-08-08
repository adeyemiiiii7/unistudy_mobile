import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:unistudy_mobile/core/config.dart';

class AuthService {
  final http.Client _client = http.Client();

  Future<bool> _testConnection() async {
    try {
      final uri = Uri.parse('${Config.apiBaseUrl}/health');
      final response = await _client.get(uri).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('Health check timeout');
          return http.Response('Timeout', 408);
        },
      );
      print('Health check status: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      print('Health check failed: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      // Log the API URL being used
      Config.logApiUrl();
      
      // Test connection first
      final isConnected = await _testConnection();
      if (!isConnected) {
        throw Exception('Unable to connect to the server. Please check if the server is running.');
      }

      final uri = Uri.parse('${Config.apiBaseUrl}/auth/login');
      print('Attempting to connect to: $uri');

      final response = await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(
        Duration(milliseconds: Config.connectionTimeout),
        onTimeout: () {
          print('Connection timeout occurred');
          throw Exception('Connection timeout. Please check your internet connection and try again.');
        },
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Login failed. Please try again.');
      }
    } on SocketException catch (e) {
      print('SocketException: $e');
      throw Exception('Unable to connect to the server. Please check if the server is running and try again.');
    } on HttpException catch (e) {
      print('HttpException: $e');
      throw Exception('HTTP error occurred. Please try again.');
    } catch (e) {
      print('Unexpected error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register(String firstName, String lastName, String email, String password) async {
    try {
      // Log the API URL being used
      Config.logApiUrl();
      
      // Test connection first
      final isConnected = await _testConnection();
      if (!isConnected) {
        throw Exception('Unable to connect to the server. Please check if the server is running.');
      }

      final uri = Uri.parse('${Config.apiBaseUrl}/auth/register');
      print('Attempting to connect to: $uri');

      final response = await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
        }),
      ).timeout(
        Duration(milliseconds: Config.connectionTimeout),
        onTimeout: () {
          print('Connection timeout occurred');
          throw Exception('Connection timeout. Please check your internet connection and try again.');
        },
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Registration failed. Please try again.');
      }
    } on SocketException catch (e) {
      print('SocketException: $e');
      throw Exception('Unable to connect to the server. Please check if the server is running and try again.');
    } on HttpException catch (e) {
      print('HttpException: $e');
      throw Exception('HTTP error occurred. Please try again.');
    } catch (e) {
      print('Unexpected error: $e');
      rethrow;
    }
  }
} 