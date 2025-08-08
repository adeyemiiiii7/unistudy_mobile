import 'package:flutter/material.dart';
import 'package:unistudy_mobile/Features/leader/services/leader_profile_service.dart';

class LeaderProfileProvider extends ChangeNotifier {
  final LeaderProfileService _profileService = LeaderProfileService();
  
  Map<String, dynamic>? _profileData;
  bool _isLoading = false;
  String? _error;
  static const int MAX_JOINED_GROUPS = 9;

  // Getters
  Map<String, dynamic>? get profileData => _profileData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Get joined groups count
  int get joinedGroupsCount => _profileData?['joinedGroups']?.length ?? 0;
  
  // Check if can join more groups
  bool get canJoinMoreGroups => joinedGroupsCount < MAX_JOINED_GROUPS;
  
  // Get remaining slots
  int get remainingSlots => MAX_JOINED_GROUPS - joinedGroupsCount;

  // Fetch profile data
  Future<void> fetchProfile(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 [LeaderProfileProvider] Starting to fetch profile data');
      print('🔑 [LeaderProfileProvider] Token available: ${token.isNotEmpty}');
      
      _profileData = await _profileService.getLeaderProfile(token);
      print('✅ [LeaderProfileProvider] Profile data fetched successfully');
      print('📊 [LeaderProfileProvider] Profile data: $_profileData');
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ [LeaderProfileProvider] Error fetching profile: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
} 