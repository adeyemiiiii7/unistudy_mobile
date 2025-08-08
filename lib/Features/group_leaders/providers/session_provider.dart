import 'package:flutter/material.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/session_service.dart';
import 'package:unistudy_mobile/Features/services/auth_service.dart';

class SessionProvider extends ChangeNotifier {
  SessionService _sessionService;
  List<Map<String, dynamic>> _upcomingSessions = [];
  bool _isLoadingSessions = false;
  String? _sessionsError;
  bool _isCreatingSession = false;
  String? _createSessionError;
  List<Map<String, dynamic>> _sessionHistory = [];
  bool _isLoadingSessionHistory = false;
  String? _sessionHistoryError;

  SessionProvider(this._sessionService);

  // Getters
  List<Map<String, dynamic>> get upcomingSessions => _upcomingSessions;
  bool get isLoadingSessions => _isLoadingSessions;
  String? get sessionsError => _sessionsError;
  bool get isCreatingSession => _isCreatingSession;
  String? get createSessionError => _createSessionError;
  List<Map<String, dynamic>> get sessionHistory => _sessionHistory;
  bool get isLoadingSessionHistory => _isLoadingSessionHistory;
  String? get sessionHistoryError => _sessionHistoryError;

  // Factory method to create a SessionProvider with proper dependencies
  static Future<SessionProvider> create() async {
    print('Creating SessionProvider instance...'); // Debug log
    try {
      final authService = await AuthService.create();
      print('AuthService created, token: ${authService.token != null ? 'exists' : 'null'}'); // Debug log
      
      if (authService.token == null) {
        print('No token found in AuthService'); // Debug log
        throw Exception('Not authenticated');
      }
      
      final sessionService = SessionService(authService);
      print('SessionService created with AuthService'); // Debug log
      
      final provider = SessionProvider(sessionService);
      print('SessionProvider instance created successfully'); // Debug log
      
      // Skip auto-fetching upcoming sessions since endpoint has issues
      // await provider.fetchUpcomingSessions();
      
      return provider;
    } catch (e) {
      print('Error creating SessionProvider: $e'); // Debug log
      rethrow;
    }
  }

  // Fetch upcoming sessions
  Future<void> fetchUpcomingSessions() async {
    if (_isLoadingSessions) return;

    _isLoadingSessions = true;
    _sessionsError = null;
    notifyListeners();

    try {
      print('Fetching upcoming sessions...'); // Debug log
      _upcomingSessions = await _sessionService.getUpcomingSessions();
      print('Upcoming sessions fetched successfully: ${_upcomingSessions.length} sessions'); // Debug log
      
      // Sort sessions by start time
      _upcomingSessions.sort((a, b) {
        final aTime = DateTime.parse(a['startTime']);
        final bTime = DateTime.parse(b['startTime']);
        return aTime.compareTo(bTime);
      });
    } catch (e) {
      print('Error fetching sessions in provider: $e'); // Debug log
      _sessionsError = e.toString();
    } finally {
      _isLoadingSessions = false;
      notifyListeners();
    }
  }

  // Create a new study session
  Future<Map<String, dynamic>?> createStudySession({
    required String title,
    required String description,
    required String location,
    required DateTime startTime,
    required DateTime endTime,
    bool isRecurring = false,
    String? recurrencePattern,
    required String studyGroupId,
  }) async {
    _isCreatingSession = true;
    _createSessionError = null;
    notifyListeners();

    try {
      print('Creating study session with title: $title'); // Debug log
      print('Study group ID: $studyGroupId'); // Debug log
      
      final session = await _sessionService.createStudySession(
        title: title,
        description: description,
        location: location,
        startTime: startTime,
        endTime: endTime,
        isRecurring: isRecurring,
        studyGroupId: studyGroupId,
      );
      
      print('Study session created successfully: ${session['id']}'); // Debug log
      
      // Refresh the sessions list
      await fetchUpcomingSessions();
      
      return session;
    } catch (e) {
      print('Error creating session in provider: $e'); // Debug log
      _createSessionError = e.toString();
      return null;
    } finally {
      _isCreatingSession = false;
      notifyListeners();
    }
  }

  // Record session attendance
  Future<Map<String, dynamic>?> recordSessionAttendance({
    required String sessionId,
    required String status,
    required int attendeeCount,
    String? notes,
  }) async {
    bool _isRecordingAttendance = true;
    String? _recordAttendanceError;
    notifyListeners();

    try {
      print('Recording attendance for session: $sessionId'); // Debug log
      
      final session = await _sessionService.recordSessionAttendance(
        sessionId: sessionId,
        status: status,
        attendeeCount: attendeeCount,
        notes: notes,
      );
      
      print('Session attendance recorded successfully: ${session['id']}'); // Debug log
      
      // Refresh the sessions list
      await fetchUpcomingSessions();
      
      return session;
    } catch (e) {
      print('Error recording attendance in provider: $e'); // Debug log
      _recordAttendanceError = e.toString();
      return null;
    } finally {
      _isRecordingAttendance = false;
      notifyListeners();
    }
  }

  // Format date time to a readable string
  String formatDateTime(DateTime dateTime) {
    return _sessionService.formatDateTime(dateTime);
  }

  // Add the updateService method to the SessionProvider class
  void updateService(SessionService service) {
    _sessionService = service;
    // Don't call notifyListeners() here to avoid setState during build
    print('SessionProvider service updated'); // Debug log
  }

  // Fetch session history
  Future<void> fetchSessionHistory() async {
    if (_isLoadingSessionHistory) return;

    _isLoadingSessionHistory = true;
    _sessionHistoryError = null;
    notifyListeners();

    try {
      print('Fetching session history...'); // Debug log
      final history = await _sessionService.getSessionHistory();
      
      print('Raw response data for debugging:'); // Debug log
      for (final session in history) {
        print('Session: ${session.toString()}'); // Print each session
      }
      
      _sessionHistory = history;
      print('Session history fetched successfully: ${_sessionHistory.length} sessions'); // Debug log
      
      // Sort sessions by start time (most recent first)
      if (_sessionHistory.isNotEmpty && _sessionHistory[0]['startTime'] != null) {
        try {
          _sessionHistory.sort((a, b) {
            if (a['startTime'] == null || b['startTime'] == null) return 0;
            final DateTime aTime = DateTime.parse(a['startTime']);
            final DateTime bTime = DateTime.parse(b['startTime']);
            return bTime.compareTo(aTime); // Descending order (newest first)
          });
          print('Sessions sorted by date'); // Debug log
        } catch (e) {
          print('Error sorting sessions: $e'); // Debug log
        }
      }
    } catch (e) {
      print('Error fetching session history in provider: $e'); // Debug log
      _sessionHistoryError = e.toString();
    } finally {
      _isLoadingSessionHistory = false;
      notifyListeners();
    }
  }
} 