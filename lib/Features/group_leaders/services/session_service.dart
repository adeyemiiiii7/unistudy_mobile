import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/core/constants/api_constants.dart';
import 'package:unistudy_mobile/Features/group_leaders/providers/group_provider.dart';

/// Service for managing study sessions for group leaders
class SessionService {
  final AuthService _authService;

  SessionService(this._authService);

  /// Create a new study session
  Future<Map<String, dynamic>> createStudySession({
    required String title,
    required String description,
    required String location,
    required DateTime startTime,
    required DateTime endTime,
    required bool isRecurring,
    required String studyGroupId,
  }) async {
    final token = _authService.token;
    if (token == null) {
      print('Token is null! User is not authenticated.'); // Debug log
      throw Exception('Not authenticated');
    }

    print('Creating session with token: ${token.substring(0, 10)}...'); // Debug log
    print('Study group ID: $studyGroupId'); // Debug log
    print('Session details: title=$title, location=$location, start=${startTime.toIso8601String()}'); // Debug log

    try {
      print('Sending POST request to ${ApiConstants.baseUrl}/api/study-group-leader/sessions'); // Debug log
      
      final requestBody = {
        'title': title,
        'description': description,
        'location': location,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'isRecurring': isRecurring,
        'studyGroupId': studyGroupId,
      };
      
      print('Request body: ${jsonEncode(requestBody)}'); // Debug log
      
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/study-group-leader/sessions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 201 || response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          if (data['success'] == true && data['data'] != null) {
            print('Successfully created session!'); // Debug log
            return data['data'];
          } else {
            print('Invalid response format: ${response.body}'); // Debug log
            throw Exception('Invalid response format: ${response.body}');
          }
        } catch (parseError) {
          print('Error parsing response: $parseError'); // Debug log
          throw Exception('Error parsing response: $parseError');
        }
      } else {
        try {
          final error = jsonDecode(response.body);
          print('API error: ${error['message'] ?? 'Unknown error'}'); // Debug log
          throw Exception(error['message'] ?? 'Failed to create study session');
        } catch (parseError) {
          print('Error parsing error response: $parseError'); // Debug log
          throw Exception('Server error (${response.statusCode}): ${response.body}');
        }
      }
    } catch (e) {
      print('Error creating session: $e'); // Debug log
      rethrow;
    }
  }

  /// Get all upcoming sessions for the leader
  Future<List<Map<String, dynamic>>> getUpcomingSessions() async {
    final token = _authService.token;
    if (token == null) {
      throw Exception('Not authenticated');
    }

    print('Fetching sessions with token: ${token.substring(0, 10)}...'); // Debug log

    try {
      // Use the API endpoint that doesn't require a specific group ID
      // The backend will find the active group based on the authenticated user
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/study-group-leader/sessions?upcoming=true&includeDetails=true'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> sessions = data['data'];
          print('Successfully fetched ${sessions.length} sessions'); // Debug log
          return sessions.cast<Map<String, dynamic>>();
        } else {
          throw Exception('Invalid response format: ${response.body}');
        }
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to fetch upcoming sessions');
      }
    } catch (e) {
      print('Error fetching sessions: $e'); // Debug log
      rethrow;
    }
  }

  /// Format date time to a readable string
  String formatDateTime(DateTime dateTime) {
    // Format: "Mon, Jan 1, 2021 at 10:00 AM"
    return "${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
  }
  
  /// Record session attendance
  Future<Map<String, dynamic>> recordSessionAttendance({
    required String sessionId,
    required String status,
    required int attendeeCount,
    String? notes,
  }) async {
    final token = _authService.token;
    if (token == null) {
      print('Token is null! User is not authenticated.'); // Debug log
      throw Exception('Not authenticated');
    }

    print('Recording attendance for session: $sessionId'); // Debug log
    print('Status: $status, Attendees: $attendeeCount'); // Debug log

    try {
      print('Sending PUT request to ${ApiConstants.baseUrl}/api/study-group-leader/sessions/$sessionId/record'); // Debug log
      
      final requestBody = {
        'status': status,
        'attendeeCount': attendeeCount,
        'notes': notes ?? '',
      };
      
      print('Request body: ${jsonEncode(requestBody)}'); // Debug log
      
      final response = await http.put(
        Uri.parse('${ApiConstants.baseUrl}/api/study-group-leader/sessions/$sessionId/record'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      );

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          if (data['success'] == true && data['data'] != null) {
            print('Successfully recorded attendance!'); // Debug log
            return data['data'];
          } else {
            print('Invalid response format: ${response.body}'); // Debug log
            throw Exception('Invalid response format: ${response.body}');
          }
        } catch (parseError) {
          print('Error parsing response: $parseError'); // Debug log
          throw Exception('Error parsing response: $parseError');
        }
      } else {
        try {
          final error = jsonDecode(response.body);
          print('API error: ${error['message'] ?? 'Unknown error'}'); // Debug log
          throw Exception(error['message'] ?? 'Failed to record session attendance');
        } catch (parseError) {
          print('Error parsing error response: $parseError'); // Debug log
          throw Exception('Server error (${response.statusCode}): ${response.body}');
        }
      }
    } catch (e) {
      print('Error recording attendance: $e'); // Debug log
      rethrow;
    }
  }

  /// Get session history for the leader's active study group
  Future<List<Map<String, dynamic>>> getSessionHistory() async {
    final token = _authService.token;
    if (token == null) {
      print('Token is null! User is not authenticated.'); // Debug log
      throw Exception('Not authenticated');
    }

    print('Fetching session history with token: ${token.substring(0, 10)}...'); // Debug log

    try {
      print('Sending GET request to ${ApiConstants.baseUrl}/api/study-group-leader/session-history'); // Debug log
      
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/study-group-leader/session-history'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('Response status: ${response.statusCode}'); // Debug log
      print('Response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);
          if (data['success'] == true && data['data'] != null) {
            final List<dynamic> sessions = data['data'];
            print('Successfully fetched ${sessions.length} session history records'); // Debug log
            
            // Process the session data to ensure it has the expected format
            final processedSessions = sessions.map((session) {
              // Make sure each session has the needed fields in the correct format for display
              return {
                'id': session['id'],
                'title': session['title'] ?? 'No Title',
                'date': session['date'] ?? 'Unknown Date',
                'time': session['time'] ?? 'Unknown Time',
                'location': session['location'] ?? 'Unknown Location',
                'status': session['status'] ?? (session['completed'] ? 'Held' : 'Canceled'),
                'attendees': session['attendeeCount'] ?? 0,
                'attendeeCount': session['attendeeCount'] ?? 0,
                'notes': session['notes'] ?? '',
                'courseCode': session['courseCode'] ?? 'N/A',
                'completed': session['completed'] ?? false,
                'isPast': session['isPast'] ?? true,
                'startTime': session['startTime'],
              };
            }).toList();
            
            // Debug log to see the processed data
            if (processedSessions.isNotEmpty) {
              print('First processed session: ${processedSessions[0]}'); // Debug log
            }
            
            return processedSessions.cast<Map<String, dynamic>>();
          } else {
            print('Invalid response format: ${response.body}'); // Debug log
            throw Exception('Invalid response format: ${response.body}');
          }
        } catch (parseError) {
          print('Error parsing response: $parseError'); // Debug log
          throw Exception('Error parsing response: $parseError');
        }
      } else {
        try {
          final error = jsonDecode(response.body);
          print('API error: ${error['message'] ?? 'Unknown error'}'); // Debug log
          throw Exception(error['message'] ?? 'Failed to fetch session history');
        } catch (parseError) {
          print('Error parsing error response: $parseError'); // Debug log
          throw Exception('Server error (${response.statusCode}): ${response.body}');
        }
      }
    } catch (e) {
      print('Error fetching session history: $e'); // Debug log
      rethrow;
    }
  }
} 