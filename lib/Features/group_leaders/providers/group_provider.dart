import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/group_service.dart';
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/models/course.dart';
import 'package:unistudy_mobile/Features/mock/mock_courses.dart';

class GroupProvider extends ChangeNotifier {
  GroupService _groupService;
  List<Map<String, dynamic>>? _studyGroups;
  Map<String, dynamic>? _currentGroupDetails;
  bool _isLoadingGroups = false;
  bool _isLoadingGroupDetails = false;
  String? _groupsError;
  String? _groupDetailsError;

  // Available courses for creating study groups
  List<Course>? _availableCourses;
  bool _isLoadingCourses = false;
  String? _coursesError;

  GroupProvider(this._groupService);

  // Getters
  List<Map<String, dynamic>>? get studyGroups => _studyGroups;
  Map<String, dynamic>? get currentGroupDetails => _currentGroupDetails;
  bool get isLoadingGroups => _isLoadingGroups;
  bool get isLoadingGroupDetails => _isLoadingGroupDetails;
  String? get groupsError => _groupsError;
  String? get groupDetailsError => _groupDetailsError;
  List<Course>? get availableCourses => _availableCourses;
  bool get isLoadingCourses => _isLoadingCourses;
  String? get coursesError => _coursesError;
  
  // Get the ID of the first group, or null if no groups
  String? get firstGroupId {
    if (_studyGroups != null && _studyGroups!.isNotEmpty) {
      return _studyGroups![0]['id'];
    }
    return null;
  }
  
  // Check if we have any groups
  bool get hasGroups => _studyGroups != null && _studyGroups!.isNotEmpty;

  // Method to copy data from another GroupProvider
  void copyFrom(GroupProvider other) {
    _studyGroups = other._studyGroups;
    _currentGroupDetails = other._currentGroupDetails;
    _isLoadingGroups = other._isLoadingGroups;
    _isLoadingGroupDetails = other._isLoadingGroupDetails;
    _groupsError = other._groupsError;
    _groupDetailsError = other._groupDetailsError;
    
    // Use microtask to avoid calling notifyListeners during build
    Future.microtask(() {
      notifyListeners();
    });
  }

  // Factory method to create a GroupProvider with proper dependencies
  static Future<GroupProvider> create() async {
    print('Creating GroupProvider instance...'); // Debug log
    try {
      final authService = await AuthService.create();
      print('AuthService created, token: ${authService.token != null ? 'exists' : 'null'}'); // Debug log
      
      if (authService.token == null) {
        print('No token found in AuthService'); // Debug log
        throw Exception('Not authenticated');
      }
      
      final groupService = GroupService(authService);
      print('GroupService created with AuthService'); // Debug log
      
      final provider = GroupProvider(groupService);
      print('GroupProvider instance created successfully'); // Debug log
      return provider;
    } catch (e) {
      print('Error creating GroupProvider: $e'); // Debug log
      rethrow;
    }
  }

  // Fetch all study groups for the current leader
  Future<void> fetchMyStudyGroups() async {
    if (_isLoadingGroups) return;

    _isLoadingGroups = true;
    _groupsError = null;
    
    // Use microtask to avoid calling notifyListeners during build
    Future.microtask(() {
      notifyListeners();
    });

    try {
      print('Fetching my study groups...'); // Debug log
      _studyGroups = await _groupService.getMyStudyGroups();
      print('Study groups fetched successfully: ${_studyGroups?.length} groups'); // Debug log
    } catch (e) {
      print('Error fetching study groups in provider: $e'); // Debug log
      _groupsError = e.toString();
    } finally {
      _isLoadingGroups = false;
      
      // Use microtask to avoid calling notifyListeners during build
      Future.microtask(() {
        notifyListeners();
      });
    }
  }

  // Fetch details for a specific study group
  Future<void> fetchStudyGroupDetails(String groupId) async {
    if (_isLoadingGroupDetails) return;

    _isLoadingGroupDetails = true;
    _groupDetailsError = null;
    
    // Use microtask to avoid calling notifyListeners during build
    Future.microtask(() {
      notifyListeners();
    });

    try {
      print('Fetching study group details for ID: $groupId'); // Debug log
      _currentGroupDetails = await _groupService.getStudyGroupDetails(groupId);
      print('Study group details fetched successfully: ${_currentGroupDetails?['name']}'); // Debug log
      print('Current group details: $_currentGroupDetails'); // Debug log
      
      // If we couldn't get group details but have groups list, use the matching one from there
      if (_currentGroupDetails == null && _studyGroups != null) {
        print('Trying to find group in studyGroups list'); // Debug log
        final matchingGroup = _studyGroups!.firstWhere(
          (group) => group['id'] == groupId,
          orElse: () => {},
        );
        
        if (matchingGroup.isNotEmpty) {
          print('Found matching group in studyGroups: ${matchingGroup['name']}'); // Debug log
          _currentGroupDetails = matchingGroup;
        }
      }
    } catch (e) {
      print('Error fetching group details in provider: $e'); // Debug log
      _groupDetailsError = e.toString();
    } finally {
      _isLoadingGroupDetails = false;
      
      // Use microtask to avoid calling notifyListeners during build
      Future.microtask(() {
        notifyListeners();
      });
    }
  }

  // Fetch available courses for creating study groups
  Future<void> fetchAvailableCourses() async {
    try {
      _isLoadingCourses = true;
      _coursesError = null;
      Future.microtask(() { notifyListeners(); });

      try {
        // Try to fetch from API first
        final courseData = await _groupService.fetchAvailableCourses();
        _availableCourses = courseData.map((data) => Course.fromJson(data)).toList();
        print('Successfully fetched ${_availableCourses?.length ?? 0} courses from API');
      } catch (apiError) {
        print('API error, using mock data: $apiError');
        // Fall back to mock data on error
        _availableCourses = MockCourses.getMockCourses();
        // Set an error message to indicate we're using mock data
        _coursesError = 'Using offline data. Some information may be outdated.';
      }
      
      _isLoadingCourses = false;
      notifyListeners();
    } catch (e) {
      _isLoadingCourses = false;
      _coursesError = 'Failed to load courses: $e';
      notifyListeners();
    }
  }

  // Create a new study group
  Future<Map<String, dynamic>> createStudyGroupWithCourse({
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
      _isLoadingGroups = true;
      _groupsError = null;
      Future.microtask(() { notifyListeners(); });

      final result = await _groupService.createStudyGroup(
        name: name,
        courseId: courseId,
        description: description,
        maxMembers: maxMembers,
        location: location,
        requirements: requirements,
        semester: semester,
        academicYear: academicYear,
      );

      // Add the new group to the list if we already have groups loaded
      if (_studyGroups != null) {
        _studyGroups!.add(result);
      }

      _isLoadingGroups = false;
      Future.microtask(() { notifyListeners(); });
      return result;
    } catch (e) {
      _isLoadingGroups = false;
      _groupsError = e.toString();
      Future.microtask(() { notifyListeners(); });
      rethrow;
    }
  }

  // Update an existing study group
  Future<Map<String, dynamic>?> updateStudyGroup({
    required String groupId,
    String? name,
    String? description,
    int? capacity,
  }) async {
    try {
      print('Updating study group ID: $groupId'); // Debug log
      final updatedGroup = await _groupService.updateStudyGroup(
        groupId: groupId,
        name: name,
        description: description,
        capacity: capacity,
      );
      
      // Update the current group details if this is the group we're viewing
      if (_currentGroupDetails != null && _currentGroupDetails!['id'] == groupId) {
        _currentGroupDetails = updatedGroup;
      }
      
      // Update the group in the list if we already have a list loaded
      if (_studyGroups != null) {
        final index = _studyGroups!.indexWhere((group) => group['id'] == groupId);
        if (index != -1) {
          _studyGroups![index] = updatedGroup;
        }
        
        // Use microtask to avoid calling notifyListeners during build
        Future.microtask(() {
          notifyListeners();
        });
      }
      
      return updatedGroup;
    } catch (e) {
      print('Error updating study group in provider: $e'); // Debug log
      throw Exception('Failed to update study group: $e');
    }
  }

  // Refresh all data
  Future<void> refreshAllData() async {
    print('Refreshing all group data'); // Debug log
    
    try {
      await fetchMyStudyGroups();
    } catch (e) {
      print('Error refreshing study groups: $e'); // Debug log
      // Continue with other data even if study groups fail
    }
    
    // If we have a current group details, refresh it too
    if (_currentGroupDetails != null && _currentGroupDetails!['id'] != null) {
      try {
        await fetchStudyGroupDetails(_currentGroupDetails!['id']);
      } catch (e) {
        print('Error refreshing group details: $e'); // Debug log
      }
    }
    
    print('All group data refreshed.'); // Debug log
  }

  // Add the updateService method to the GroupProvider class
  void updateService(GroupService service) {
    _groupService = service;
    // Don't call notifyListeners() here to avoid setState during build
    print('GroupProvider service updated'); // Debug log
  }

  // Ensure service is initialized
  Future<void> _ensureServiceInitialized() async {
    if (_groupService == null) {
      throw Exception('GroupService is not initialized');
    }
  }
} 