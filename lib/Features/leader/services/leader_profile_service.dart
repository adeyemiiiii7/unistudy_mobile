import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:unistudy_mobile/core/config.dart';

class LeaderProfileService {
  final http.Client _client = http.Client();

  Future<Map<String, dynamic>> getLeaderProfile(String token) async {
    try {
      final uri = Uri.parse('${Config.apiBaseUrl}/study-group-leader/profile');
      print('🔍 [LeaderProfileService] Fetching profile from: $uri');
      print('🔑 [LeaderProfileService] Using token: ${token.substring(0, 10)}...');

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        Duration(milliseconds: Config.connectionTimeout),
        onTimeout: () {
          print('⏰ [LeaderProfileService] Connection timeout occurred');
          throw Exception('Connection timeout. Please check your internet connection and try again.');
        },
      );

      print('📡 [LeaderProfileService] Response status code: ${response.statusCode}');
      print('📦 [LeaderProfileService] Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ [LeaderProfileService] Successfully fetched profile data');
        return data;
      } else {
        print('❌ [LeaderProfileService] Error response: ${response.body}');
        throw Exception('Failed to fetch profile data: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 [LeaderProfileService] Error fetching profile: $e');
      rethrow;
    }
  }
} 