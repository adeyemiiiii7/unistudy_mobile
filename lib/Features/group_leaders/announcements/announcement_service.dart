import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/core/constants/api_constants.dart';
import 'announcement.dart';

class AnnouncementService {
  final String baseUrl;
  final AuthService _authService;

  AnnouncementService(this._authService) : baseUrl = '${ApiConstants.baseUrl}/api';

  Future<List<Announcement>> getAnnouncements() async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('No authentication token available');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/study-group-leader/announcements'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          final List<dynamic> announcementsData = responseData['data'];
          return announcementsData
              .map((json) => Announcement.fromJson(json))
              .toList();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch announcements');
        }
      } else {
        throw Exception('Failed to fetch announcements: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching announcements: $e');
    }
  }

  Future<Announcement> createAnnouncement({
    required String title,
    required String content,
    required String studyGroupId,
    List<String> attachments = const [],
    bool isPinned = false,
  }) async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('No authentication token available');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/announcements'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'title': title,
          'content': content,
          'studyGroupId': studyGroupId,
          'attachments': attachments.map((url) => {'url': url}).toList(),
          'isPinned': isPinned,
        }),
      );

      if (response.statusCode == 201) {
        return Announcement.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create announcement');
      }
    } catch (e) {
      throw Exception('Error creating announcement: $e');
    }
  }

  Future<void> deleteAnnouncement(String announcementId) async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('No authentication token available');
      }

      final response = await http.delete(
        Uri.parse('$baseUrl/announcements/$announcementId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete announcement');
      }
    } catch (e) {
      throw Exception('Error deleting announcement: $e');
    }
  }

  Future<Announcement> togglePin(String announcementId) async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('No authentication token available');
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/announcements/$announcementId/toggle-pin'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          return Announcement.fromJson(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to toggle pin status');
        }
      } else {
        throw Exception('Failed to toggle pin status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error toggling pin status: $e');
    }
  }

  Future<Announcement> updateAnnouncement({
    required String announcementId,
    String? title,
    String? content,
    List<String>? attachments,
    bool? isPinned,
  }) async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('No authentication token available');
      }

      final Map<String, dynamic> updates = {};
      if (title != null) updates['title'] = title;
      if (content != null) updates['content'] = content;
      if (attachments != null) {
        updates['attachments'] = attachments.map((url) => {'url': url}).toList();
      }
      if (isPinned != null) updates['isPinned'] = isPinned;

      final response = await http.patch(
        Uri.parse('$baseUrl/announcements/$announcementId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(updates),
      );

      if (response.statusCode == 200) {
        return Announcement.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update announcement');
      }
    } catch (e) {
      throw Exception('Error updating announcement: $e');
    }
  }
} 