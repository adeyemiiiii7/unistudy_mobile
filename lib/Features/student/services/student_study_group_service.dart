import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:unistudy_mobile/core/config.dart';

class StudentStudyGroupService {
  final http.Client _client = http.Client();

  // Get all study groups for the current student
  Future<List<Map<String, dynamic>>> getAllStudyGroups(String token) async {
    try {
      if (token.isEmpty) {
        throw Exception('Not authenticated');
      }

      final uri = Uri.parse('${Config.apiBaseUrl}/study-group-student/groups');
      print('Fetching all study groups from: $uri');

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
        print('Parsed study groups: $data');
        return List<Map<String, dynamic>>.from(data);
      } else if (response.statusCode == 404) {
        return [];
      } else if (response.statusCode == 403) {
        throw Exception('You are not authorized to view study groups');
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to fetch study groups');
      }
    } catch (e) {
      print('Error fetching study groups: $e');
      rethrow;
    }
  }

  // Get study group details
  Future<Map<String, dynamic>> getStudyGroupDetails(String groupId, String token) async {
    try {
      if (token.isEmpty) {
        throw Exception('Not authenticated');
      }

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

  // Get study group announcements
  Future<List<Map<String, dynamic>>> getStudyGroupAnnouncements(String token, String groupId) async {
    try {
      final response = await http.get(
        Uri.parse('${Config.apiBaseUrl}/study-group-student/groups/$groupId/announcements'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          final List<dynamic> announcements = responseData['data'];
          return announcements.map((announcement) => {
            'id': announcement['id'],
            'title': announcement['title'],
            'content': announcement['content'],
            'date': announcement['createdAt'],
            'isPinned': announcement['isPinned'] ?? false,
          }).toList();
        }
      }
      
      throw Exception('Failed to load announcements');
    } catch (e) {
      print('Error fetching announcements: $e');
      throw Exception('Failed to load announcements: $e');
    }
  }

  // Get study group sessions
  Future<List<Map<String, dynamic>>> getStudyGroupSessions(String token, String groupId) async {
    try {
      final response = await http.get(
        Uri.parse('${Config.apiBaseUrl}/study-group-student/groups/$groupId/sessions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          final List<dynamic> sessions = responseData['data'];
          return sessions.map((session) => {
            'id': session['id'],
            'title': session['title'],
            'description': session['description'],
            'date': session['date'],
            'time': session['time'],
            'location': session['location'],
            'isRecurring': session['isRecurring'] ?? false,
            'recurrencePattern': session['recurrencePattern'],
            'status': session['status'],
          }).toList();
        }
      }
      
      throw Exception('Failed to load sessions');
    } catch (e) {
      print('Error fetching sessions: $e');
      throw Exception('Failed to load sessions: $e');
    }
  }
} 