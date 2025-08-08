import 'package:flutter/material.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/leader_service.dart';
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/session_service.dart';

class LeaderProvider extends ChangeNotifier {
  LeaderService _leaderService;
  Map<String, dynamic>? _statistics;
  List<Map<String, dynamic>> _upcomingSessions = []; // Initialize with empty list
  bool _isLoadingStatistics = false;
  bool _isLoadingSessions = false;
  String? _statisticsError;
  String? _sessionsError;

  LeaderProvider(this._leaderService) {
    // Initialize the upcoming sessions with empty list
    _upcomingSessions = [];
  }

  // Getters
  Map<String, dynamic>? get statistics => _statistics;
  List<Map<String, dynamic>> get upcomingSessions => _upcomingSessions; // Never null
  bool get isLoadingStatistics => _isLoadingStatistics;
  bool get isLoadingSessions => _isLoadingSessions;
  String? get statisticsError => _statisticsError;
  String? get sessionsError => _sessionsError;

  // Method to update the service instance
  void updateService(LeaderService service) {
    _leaderService = service;
    // Don't call notifyListeners() here to avoid setState during build
    print('LeaderProvider service updated'); // Debug log
  }

  // Method to copy data from another LeaderProvider
  void copyFrom(LeaderProvider other) {
    _statistics = other._statistics;
    _upcomingSessions = other._upcomingSessions;
    _isLoadingStatistics = other._isLoadingStatistics;
    _isLoadingSessions = other._isLoadingSessions;
    _statisticsError = other._statisticsError;
    _sessionsError = other._sessionsError;
    notifyListeners();
  }

  // Factory method to create a LeaderProvider with proper dependencies
  static Future<LeaderProvider> create() async {
    print('Creating LeaderProvider instance...'); // Debug log
    try {
      final authService = await AuthService.create();
      print('AuthService created, token: ${authService.token != null ? 'exists' : 'null'}'); // Debug log
      
      if (authService.token == null) {
        print('No token found in AuthService'); // Debug log
        throw Exception('Not authenticated');
      }
      
      final leaderService = LeaderService(authService);
      print('LeaderService created with AuthService'); // Debug log
      
      final provider = LeaderProvider(leaderService);
      print('LeaderProvider instance created successfully'); // Debug log
      return provider;
    } catch (e) {
      print('Error creating LeaderProvider: $e'); // Debug log
      rethrow;
    }
  }

  // Fetch leader statistics
  Future<void> fetchLeaderStatistics() async {
    if (_isLoadingStatistics) return;

    _isLoadingStatistics = true;
    _statisticsError = null;
    notifyListeners();

    try {
      print('Fetching leader statistics...'); // Debug log
      _statistics = await _leaderService.getLeaderStatistics();
      print('Leader statistics fetched successfully: $_statistics'); // Debug log
    } catch (e) {
      print('Error fetching statistics in provider: $e'); // Debug log
      _statisticsError = e.toString();
    } finally {
      _isLoadingStatistics = false;
      notifyListeners();
    }
  }

  // Fetch upcoming sessions from API
  Future<void> fetchUpcomingSessions() async {
    if (_isLoadingSessions) return;

    _isLoadingSessions = true;
    _sessionsError = null;
    notifyListeners();

    try {
      print('Fetching upcoming sessions via LeaderProvider...'); // Debug log
      
      // Use the SessionProvider/Service to get upcoming sessions
      final sessionService = await SessionService(await AuthService.create());
      _upcomingSessions = await sessionService.getUpcomingSessions();
      
      print('Upcoming sessions fetched successfully: ${_upcomingSessions.length} sessions'); // Debug log
      print('First session: ${_upcomingSessions.isNotEmpty ? _upcomingSessions[0] : "none"}'); // Debug log
    } catch (e) {
      print('Error fetching sessions in LeaderProvider: $e'); // Debug log
      _sessionsError = e.toString();
    } finally {
      _isLoadingSessions = false;
      notifyListeners();
    }
  }

  // Refresh all data
  Future<void> refreshAllData() async {
    print('Refreshing all leader data'); // Debug log
    
    try {
      await fetchLeaderStatistics();
    } catch (e) {
      print('Error refreshing statistics: $e'); // Debug log
      // Continue with other data even if statistics fail
    }
    
    try {
      await fetchUpcomingSessions();
    } catch (e) {
      print('Error refreshing sessions: $e'); // Debug log
    }
    
    print('All leader data refreshed. Statistics: $_statistics, Sessions: ${_upcomingSessions.length}'); // Debug log
  }
} 