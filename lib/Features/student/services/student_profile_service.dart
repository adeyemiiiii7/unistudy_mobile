import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:unistudy_mobile/core/config.dart';

class StudentProfileService {
  final http.Client _client = http.Client();

  Future<Map<String, dynamic>> getStudentProfile(String token) async {
    try {
      final uri = Uri.parse('${Config.apiBaseUrl}/study-group-student/profile');
      print('🔍 [StudentProfileService] Fetching profile from: $uri');
      print('🔑 [StudentProfileService] Using token: ${token.substring(0, 10)}...');

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        Duration(milliseconds: Config.connectionTimeout),
        onTimeout: () {
          print('⏰ [StudentProfileService] Connection timeout occurred');
          throw Exception('Connection timeout. Please check your internet connection and try again.');
        },
      );

      print('📡 [StudentProfileService] Response status code: ${response.statusCode}');
      print('📦 [StudentProfileService] Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ [StudentProfileService] Successfully fetched profile data');
        return data;
      } else {
        print('❌ [StudentProfileService] Error response: ${response.body}');
        throw Exception('Failed to fetch profile data: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 [StudentProfileService] Error fetching profile: $e');
      rethrow;
    }
  }
} 