import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/core/constants/api_constants.dart';

/// Service for managing study groups for group leaders
class GroupService {
  final AuthService _authService;

  GroupService(this._authService);

  /// Fetch all study groups for the current leader
  Future<List<Map<String, dynamic>>> getMyStudyGroups() async {
    try {
      final token = _authService.token;
      print('Token in GroupService.getMyStudyGroups: ${token != null ? 'exists' : 'null'}'); // Debug log
      
      if (token == null) {
        print('No token found in GroupService.getMyStudyGroups'); // Debug log
        throw Exception('Not authenticated');
      }

      print('Fetching study groups from API...'); // Debug log
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/study-group-leader/my-groups'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('API response status code: ${response.statusCode}'); // Debug log
      print('API response body: ${response.body}'); // Debug log

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        final List<dynamic> groups = data['data'] ?? [];
        print('Study groups fetched successfully. Count: ${groups.length}'); // Debug log
        
        // Convert to List<Map<String, dynamic>>
        return groups.map((group) => group as Map<String, dynamic>).toList();
      } else {
        print('API error: ${data['message']}'); // Debug log
        throw Exception(data['message'] ?? 'Failed to fetch study groups');
      }
    } catch (e) {
      print('Error in getMyStudyGroups: $e'); // Debug log
      throw Exception('Error fetching study groups: $e');
    }
  }

  /// Get detailed information about a specific study group
  Future<Map<String, dynamic>> getStudyGroupDetails(String groupId) async {
    try {
      final token = _authService.token;
      
      if (token == null) {
        print('No token found in GroupService.getStudyGroupDetails'); // Debug log
        throw Exception('Not authenticated');
      }

      print('Fetching study group details for ID: $groupId'); // Debug log
      
      // First try to find the group in the list we already have
      final List<Map<String, dynamic>> groups = await getMyStudyGroups();
      final groupFromList = groups.firstWhere(
        (group) => group['id'] == groupId,
        orElse: () => <String, dynamic>{},
      );
      
      // If we found the group in the list, return it
      if (groupFromList.isNotEmpty) {
        print('Found group details in existing list for: ${groupFromList['name']}'); // Debug log
        return groupFromList;
      }
      
      // If we couldn't find the group in the list, use dummy data as fallback
      print('Using fallback implementation for group details'); // Debug log
      
      final dummyGroup = {
        'id': groupId,
        'name': 'Study Group $groupId',
        'course': {
          'courseCode': 'CS$groupId',
          'name': 'Computer Science $groupId'
        },
        'totalStudents': 20 + (int.tryParse(groupId) ?? 0),
        'description': 'This is a placeholder group until the API is ready.',
      };
      
      return dummyGroup;
    } catch (e) {
      print('Error in getStudyGroupDetails: $e'); // Debug log
      throw Exception('Error fetching study group details: $e');
    }
  }

  /// Create a new study group
  Future<Map<String, dynamic>> createStudyGroup({
    required String name,
    required String courseId,
    String? description,
    int? maxMembers,
    String? location,
    String? requirements,
    String? semester,
    String? academicYear,
  }) async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('Not authenticated');
      }

      // Log the request data for debugging
      print('Creating study group with parameters:');
      print('name: $name');
      print('courseId: $courseId');
      print('description: $description');
      print('maxMembers: $maxMembers');
      print('location: $location');
      print('requirements: $requirements');
      print('semester: $semester');
      print('academicYear: $academicYear');

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/study-group-leader/create'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'courseId': courseId,
          'description': description,
          'maxMembers': maxMembers ?? 20,
          'location': location ?? 'TBD',
          'requirements': requirements ?? '',
          'semester': semester ?? 'Spring',
          'academicYear': academicYear ?? '2024/2025',
        }),
      );

      // Log the response for debugging
      print('API response status: ${response.statusCode}');
      print('API response body: ${response.body}');

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        if (data['success'] == true && data['data'] != null) {
          return data['data'];
        } else {
          throw Exception('Invalid response format: ${response.body}');
        }
      } else {
        final errorMessage = data['message'] ?? 'Failed to create study group';
        
        // Provide a more specific error message for course ID issues
        if (response.statusCode == 400 && errorMessage.contains('courseId')) {
          throw Exception('Invalid Course ID format. Please ensure you are selecting a valid course.');
        }
        
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('Error creating study group: $e');
      throw Exception('Error creating study group: $e');
    }
  }

  /// Update an existing study group
  Future<Map<String, dynamic>> updateStudyGroup({
    required String groupId,
    String? name,
    String? description,
    int? capacity,
  }) async {
    try {
      final token = _authService.token;
      
      if (token == null) {
        print('No token found in GroupService.updateStudyGroup'); // Debug log
        throw Exception('Not authenticated');
      }

      // Using a placeholder implementation until API details are provided
      print('Using placeholder implementation for updating group'); // Debug log
      
      // Return a dummy updated group
      final dummyUpdatedGroup = {
        'id': groupId,
        'name': name ?? 'Study Group $groupId',
        'course': {
          'courseCode': 'CS$groupId',
          'name': 'Computer Science $groupId'
        },
        'totalStudents': 20 + (int.tryParse(groupId) ?? 0),
        'description': description ?? 'Updated description',
        'capacity': capacity ?? 50,
      };
      
      return dummyUpdatedGroup;
    } catch (e) {
      print('Error in updateStudyGroup: $e'); // Debug log
      throw Exception('Error updating study group: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchAvailableCourses() async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('Not authenticated');
      }

      print('Fetching available courses from API...'); // Debug log
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/study-group-leader/available-courses'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('API response status: ${response.statusCode}'); // Debug log
      print('API response body: ${response.body}'); // Debug log

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          final List<dynamic> coursesData = responseData['data'];
          return coursesData.cast<Map<String, dynamic>>();
        } else {
          throw Exception(responseData['message'] ?? 'Failed to fetch courses');
        }
      } else {
        throw Exception('Failed to fetch courses: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching available courses: $e');
      throw Exception('Error fetching available courses: $e');
    }
  }

  /// Get members of a study group
  Future<List<Map<String, dynamic>>> getGroupMembers() async {
    try {
      final token = _authService.token;
      if (token == null) {
        throw Exception('Not authenticated');
      }

      print('Fetching group members from API...'); // Debug log
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/study-group-leader/group-members'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('API response status code: ${response.statusCode}'); // Debug log
      print('API response body: ${response.body}'); // Debug log

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        final List<dynamic> members = data['data'] ?? [];
        print('Group members fetched successfully. Count: ${members.length}'); // Debug log
        return members.map((member) => member as Map<String, dynamic>).toList();
      } else {
        print('API error: ${data['message']}'); // Debug log
        throw Exception(data['message'] ?? 'Failed to fetch group members');
      }
    } catch (e) {
      print('Error in getGroupMembers: $e'); // Debug log
      throw Exception('Error fetching group members: $e');
    }
  }
} 