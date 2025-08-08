import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/core/constants/api_constants.dart';
import 'package:unistudy_mobile/core/config.dart';

class LeaderService {
  final AuthService _authService;
  final http.Client _client = http.Client();

  LeaderService(this._authService);

  /// Fetch leader statistics including total groups, students, and upcoming sessions
  Future<Map<String, dynamic>> getLeaderStatistics() async {
    try {
      final token = _authService.token;
      print('Token in LeaderService.getLeaderStatistics: ${token != null ? 'exists' : 'null'}'); // Debug log
      if (token == null) {
        print('No token found in LeaderService.getLeaderStatistics'); // Debug log
        throw Exception('Not authenticated');
      }

      print('Fetching leader statistics from API...'); // Debug log
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/study-group-leader/statistics'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('API response status code: ${response.statusCode}'); // Debug log
      print('API response body: ${response.body}'); // Debug log

      final data = jsonDecode(response.body);
      print('Leader statistics API response: $data'); // Debug log

      if (response.statusCode == 200) {
        // Ensure we have a valid data object with default values
        final Map<String, dynamic> statistics = data['data'] ?? {};
        print('Statistics data: $statistics'); // Debug log
        
        // Set default values for any missing fields
        final result = {
          'totalGroups': statistics['totalGroups'] ?? 0,
          'totalStudents': statistics['totalStudents'] ?? 0,
          'upcomingSessions': statistics['upcomingSessions'] ?? 0,
        };
        print('Formatted statistics result: $result'); // Debug log
        return result;
      } else {
        print('API error: ${data['message']}'); // Debug log
        throw Exception(data['message'] ?? 'Failed to fetch leader statistics');
      }
    } catch (e) {
      print('Error in getLeaderStatistics: $e'); // Debug log
      throw Exception('Error fetching leader statistics: $e');
    }
  }

  /// Fetch upcoming sessions for the leader
  Future<List<Map<String, dynamic>>> getUpcomingSessions() async {
    try {
      final token = _authService.token;
      print('Token in LeaderService.getUpcomingSessions: ${token != null ? 'exists' : 'null'}'); // Debug log
      if (token == null) {
        print('No token found in LeaderService.getUpcomingSessions'); // Debug log
        throw Exception('Not authenticated');
      }

      // Return an empty list since we're not using the API endpoint yet
      print('Using dummy data for upcoming sessions (no API call made)'); // Debug log
      return [];
    } catch (e) {
      print('Error in getUpcomingSessions: $e'); // Debug log
      throw Exception('Error fetching upcoming sessions: $e');
    }
  }

  /// Format date time to a readable string
  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final sessionDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    // Format time as HH:MM AM/PM
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final ampm = hour >= 12 ? 'PM' : 'AM';
    final formattedHour = hour % 12 == 0 ? 12 : hour % 12;
    final formattedTime = '$formattedHour:$minute $ampm';
    
    // Determine if the session is today, tomorrow, or another day
    if (sessionDate == today) {
      return 'Today, $formattedTime';
    } else if (sessionDate == tomorrow) {
      return 'Tomorrow, $formattedTime';
    } else {
      // For other days, show the day of the week
      final days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
      return '${days[dateTime.weekday % 7]}, $formattedTime';
    }
  }

  Future<Map<String, dynamic>> getLeaderProfile() async {
    try {
      final token = _authService.token;
      if (token == null) {
        print('No token found in LeaderService.getLeaderProfile'); // Debug log
        throw Exception('Not authenticated');
      }

      print('Fetching leader profile with token: ${token.substring(0, 10)}...'); // Debug log
      final response = await _client.get(
        Uri.parse('${Config.apiBaseUrl}/study-group-leader/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('Profile API response status: ${response.statusCode}'); // Debug log
      print('Profile API response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Profile data received: $data'); // Debug log
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      } else if (response.statusCode == 404) {
        throw Exception('Leader profile not found');
      } else {
        throw Exception('Failed to load leader profile');
      }
    } catch (e) {
      print('Error in getLeaderProfile: $e'); // Debug log
      throw Exception('Error fetching leader profile: $e');
    }
  }
} 