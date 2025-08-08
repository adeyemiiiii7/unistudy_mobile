import 'package:flutter/material.dart';
import 'package:unistudy_mobile/Features/student/services/student_profile_service.dart';

class StudentProfileProvider extends ChangeNotifier {
  final StudentProfileService _profileService = StudentProfileService();
  
  Map<String, dynamic>? _profileData;
  bool _isLoading = false;
  String? _error;

  // Getters
  Map<String, dynamic>? get profileData => _profileData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Fetch profile data
  Future<void> fetchProfile(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 [StudentProfileProvider] Starting to fetch profile data');
      print('🔑 [StudentProfileProvider] Token available: ${token.isNotEmpty}');
      
      _profileData = await _profileService.getStudentProfile(token);
      print('✅ [StudentProfileProvider] Profile data fetched successfully');
      print('📊 [StudentProfileProvider] Profile data: $_profileData');
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ [StudentProfileProvider] Error fetching profile: $e');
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