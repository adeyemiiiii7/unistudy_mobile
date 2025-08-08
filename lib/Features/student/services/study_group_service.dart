import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:unistudy_mobile/core/config.dart';
import 'package:unistudy_mobile/providers/user_provider.dart';
import 'package:provider/provider.dart';

class StudyGroupService {
  final String token;
  final http.Client _client = http.Client();

  StudyGroupService(this.token);

  Future<List<Map<String, dynamic>>> getAvailableGroups() async {
    try {
      print('Fetching available study groups...'); // Debug log
      final response = await _client.get(
        Uri.parse('${Config.apiBaseUrl}/study-group-student/available-groups'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('Available groups API response status: ${response.statusCode}'); // Debug log
      print('Available groups API response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print('Available groups data received: $data'); // Debug log
        
        // Convert the data to the expected format
        return data.map((group) {
          return {
            'id': group['id'],
            'name': group['name'],
            'description': group['description'],
            'courseCode': group['courseCode'],
            'courseName': group['courseName'],
            'department': group['department'],
            'level': group['level'],
            'maxMembers': group['maxMembers'],
            'currentMembers': group['currentMembers'],
            'location': group['location'],
            'semester': group['semester'],
            'academicYear': group['academicYear'],
            'leader': {
              'id': group['leader']['id'],
              'name': group['leader']['name']
            },
            'createdAt': group['createdAt']
          };
        }).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized access');
      } else {
        throw Exception('Failed to fetch available groups');
      }
    } catch (e) {
      print('Error in getAvailableGroups: $e'); // Debug log
      rethrow;
    }
  }

  // Get user's study groups
  Future<List<Map<String, dynamic>>> getMyStudyGroups(String token) async {
    try {
      final uri = Uri.parse('${Config.apiBaseUrl}/study-group-student/my-groups');
      print('Fetching study groups from: $uri');

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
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
        final List<dynamic> groups = jsonDecode(response.body);
        print('Successfully parsed study groups: $groups');
        return groups.map((group) => Map<String, dynamic>.from(group)).toList();
      } else if (response.statusCode == 404) {
        print('No groups found (404)');
        return [];
      } else {
        final error = jsonDecode(response.body);
        print('Error response: $error');
        throw Exception(error['message'] ?? 'Failed to fetch study groups');
      }
    } catch (e) {
      print('Error in getMyStudyGroups: $e');
      rethrow;
    }
  }

  // Get upcoming study sessions
  Future<List<Map<String, dynamic>>> getUpcomingSessions(String token) async {
    try {
      final uri = Uri.parse('${Config.apiBaseUrl}/study-group-student/upcoming-sessions');
      print('🔍 [StudyGroupService] Fetching upcoming sessions from: $uri');
      print('🔑 [StudyGroupService] Using token: ${token.substring(0, 10)}...');

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        Duration(milliseconds: Config.connectionTimeout),
        onTimeout: () {
          print('⏰ [StudyGroupService] Connection timeout occurred');
          throw Exception('Connection timeout. Please check your internet connection and try again.');
        },
      );

      print('📡 [StudyGroupService] Response status code: ${response.statusCode}');
      print('📦 [StudyGroupService] Raw response body: ${response.body}');
      
      if (response.statusCode == 200) {
        try {
          final List<dynamic> sessions = jsonDecode(response.body);
          print('✅ [StudyGroupService] Successfully parsed upcoming sessions: $sessions');
          print('📊 [StudyGroupService] Number of sessions: ${sessions.length}');
          
          if (sessions.isEmpty) {
            print('ℹ️ [StudyGroupService] No sessions found in response');
          } else {
            print('📝 [StudyGroupService] First session: ${sessions[0]}');
          }
          
          return sessions.map((session) => Map<String, dynamic>.from(session)).toList();
        } catch (e) {
          print('❌ [StudyGroupService] Error parsing response: $e');
          print('📦 [StudyGroupService] Response body that failed to parse: ${response.body}');
          throw Exception('Failed to parse upcoming sessions response');
        }
      } else if (response.statusCode == 404) {
        print('ℹ️ [StudyGroupService] No sessions found (404)');
        return [];
      } else {
        print('❌ [StudyGroupService] Error response: ${response.body}');
        throw Exception('Failed to fetch upcoming sessions: ${response.statusCode}');
      }
    } catch (e) {
      print('💥 [StudyGroupService] Error fetching upcoming sessions: $e');
      rethrow;
    }
  }

  // Get study group details
  Future<Map<String, dynamic>> getStudyGroupDetails(String token, String groupId) async {
    try {
      final uri = Uri.parse('${Config.apiBaseUrl}/study-group-student/groups/$groupId');
      print('Fetching study group details from: $uri');

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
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
        final data = jsonDecode(response.body);
        print('Parsed study group details: $data');
        return data;
      } else if (response.statusCode == 404) {
        throw Exception('Study group not found');
      } else if (response.statusCode == 403) {
        throw Exception('You must be a member to view study group details');
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to fetch study group details');
      }
    } catch (e) {
      print('Error fetching study group details: $e');
      rethrow;
    }
  }

  // Get study group sessions
  Future<List<Map<String, dynamic>>> getStudyGroupSessions(String token, String groupId) async {
    try {
      final uri = Uri.parse('${Config.apiBaseUrl}/study-group-student/groups/$groupId/sessions');
      print('Fetching study group sessions from: $uri');

      final response = await _client.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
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
        final data = jsonDecode(response.body);
        final sessions = data['data'] ?? [];
        print('Parsed study group sessions: $sessions');
        return sessions.map((session) => Map<String, dynamic>.from(session)).toList();
      } else if (response.statusCode == 404) {
        return [];
      } else if (response.statusCode == 403) {
        throw Exception('You are not a member of this study group');
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to fetch study group sessions');
      }
    } catch (e) {
      print('Error fetching study group sessions: $e');
      rethrow;
    }
  }
} 