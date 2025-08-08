import 'package:flutter/material.dart';
import 'package:unistudy_mobile/Features/student/services/study_group_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StudyGroupProvider with ChangeNotifier {
  late StudyGroupService _studyGroupService;
  List<Map<String, dynamic>> _myStudyGroups = [];
  List<Map<String, dynamic>> _availableGroups = [];
  List<Map<String, dynamic>> _upcomingSessions = [];
  Map<String, dynamic>? _selectedGroup;
  List<Map<String, dynamic>> _groupSessions = [];
  bool _isLoading = false;
  String? _error;

  StudyGroupProvider() {
    _initializeService();
  }

  Future<void> _initializeService() async {
    final token = await _getToken();
    _studyGroupService = StudyGroupService(token);
  }

  Future<String> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? '';
  }

  List<Map<String, dynamic>> get myStudyGroups => _myStudyGroups;
  List<Map<String, dynamic>> get availableGroups => _availableGroups;
  List<Map<String, dynamic>> get upcomingSessions => _upcomingSessions;
  Map<String, dynamic>? get selectedGroup => _selectedGroup;
  List<Map<String, dynamic>> get groupSessions => _groupSessions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch user's study groups
  Future<void> fetchMyStudyGroups(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _studyGroupService = StudyGroupService(token);
      print('Fetching study groups with token: ${token.substring(0, 10)}...');
      final groups = await _studyGroupService.getMyStudyGroups(token);
      print('Study groups fetched successfully. Count: ${groups.length}');
      print('Study groups data: $groups');
      
      if (groups.isNotEmpty) {
        _myStudyGroups = groups;
        print('Updated study groups in provider: $_myStudyGroups');
      } else {
        print('No study groups returned from API');
        _myStudyGroups = [];
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error in StudyGroupProvider.fetchMyStudyGroups: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch upcoming sessions
  Future<void> fetchUpcomingSessions(String token) async {
    print('🔄 [StudyGroupProvider] Starting to fetch upcoming sessions');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _studyGroupService = StudyGroupService(token);
      print('🔑 [StudyGroupProvider] Using token: ${token.substring(0, 10)}...');
      final sessions = await _studyGroupService.getUpcomingSessions(token);
      print('✅ [StudyGroupProvider] Successfully fetched ${sessions.length} sessions');
      
      if (sessions.isEmpty) {
        print('ℹ️ [StudyGroupProvider] No sessions returned from API');
      } else {
        print('📝 [StudyGroupProvider] First session: ${sessions[0]}');
      }
      
      _upcomingSessions = sessions;
      print('📊 [StudyGroupProvider] Updated _upcomingSessions with ${_upcomingSessions.length} sessions');
      
      _isLoading = false;
      notifyListeners();
      print('🔄 [StudyGroupProvider] Notified listeners of session update');
    } catch (e) {
      print('❌ [StudyGroupProvider] Error fetching upcoming sessions: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch study group details
  Future<void> fetchStudyGroupDetails(String token, String groupId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _studyGroupService = StudyGroupService(token);
      _selectedGroup = await _studyGroupService.getStudyGroupDetails(token, groupId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch study group sessions
  Future<void> fetchStudyGroupSessions(String token, String groupId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _studyGroupService = StudyGroupService(token);
      _groupSessions = await _studyGroupService.getStudyGroupSessions(token, groupId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear selected group data
  void clearSelectedGroup() {
    _selectedGroup = null;
    _groupSessions = [];
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> fetchAvailableGroups() async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = await _getToken();
      _studyGroupService = StudyGroupService(token);
      final groups = await _studyGroupService.getAvailableGroups();
      
      _availableGroups = groups;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to fetch available groups';
      _isLoading = false;
      notifyListeners();
      print('Error fetching available groups: $e');
    }
  }
} 