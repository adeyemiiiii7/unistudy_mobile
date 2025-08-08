import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:unistudy_mobile/Features/services/auth_service.dart';

class AnnouncementService {
  final AuthService _authService;
  static const String baseUrl = 'http://10.0.2.2:6000/api/study-group-leader';

  AnnouncementService(this._authService);

  Future<Map<String, dynamic>> createAnnouncement({
    required String title,
    required String content,
    bool isPinned = false,
    List<File>? attachments,
  }) async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('Not authenticated');
      }

      // Create multipart request
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/announcements'),
      );

      // Add headers
      request.headers['Authorization'] = 'Bearer $token';

      // Add text fields
      request.fields['title'] = title;
      request.fields['content'] = content;
      request.fields['isPinned'] = isPinned.toString();

      // Add file attachments if any
      if (attachments != null && attachments.isNotEmpty) {
        for (var i = 0; i < attachments.length; i++) {
          final file = attachments[i];
          final fileName = file.path.split('/').last;
          final fileExtension = fileName.split('.').last;
          
          request.files.add(
            await http.MultipartFile.fromPath(
              'attachments',
              file.path,
              contentType: MediaType('application', fileExtension),
            ),
          );
        }
      }

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['data'];
      } else {
        throw Exception(json.decode(response.body)['message'] ?? 'Failed to create announcement');
      }
    } catch (e) {
      print('Error creating announcement: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> togglePin(String announcementId) async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/announcements/$announcementId/pin'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'];
      } else {
        throw Exception(json.decode(response.body)['message'] ?? 'Failed to toggle pin status');
      }
    } catch (e) {
      print('Error toggling pin status: $e');
      rethrow;
    }
  }
} 