import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:unistudy_mobile/providers/user_provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/providers/leader_provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/providers/group_provider.dart';
import 'package:unistudy_mobile/Features/group_leaders/providers/session_provider.dart';
import 'package:unistudy_mobile/Features/services/auth_service.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/leader_service.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/group_service.dart';
import 'package:unistudy_mobile/Features/group_leaders/services/session_service.dart';
// Import will be uncommented when StudentProvider is implemented
// import 'package:unistudy_mobile/Features/students/providers/student_provider.dart';

/// Centralized provider setup for the entire application
class AppProviders {
  /// Get all providers for the application
  static List<ChangeNotifierProvider> getProviders() {
    return [
      // Core providers
      ChangeNotifierProvider<UserProvider>(
        create: (_) => UserProvider(),
      ),
    ];
  }
  
  /// Get role-based providers for the application
  static List<ChangeNotifierProvider> getRoleBasedProviders() {
    return [
      // Leader provider
      ChangeNotifierProvider<LeaderProvider>(
        create: (context) {
          // Create with empty service first
          final leaderProvider = LeaderProvider(LeaderService(AuthService.empty()));
          
          // Initialize with real auth service in next frame
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _initializeLeaderProvider(leaderProvider);
          });
          
          return leaderProvider;
        },
      ),
      
      // Group provider
      ChangeNotifierProvider<GroupProvider>(
        create: (context) {
          // Create with empty service first
          final groupProvider = GroupProvider(GroupService(AuthService.empty()));
          
          // Initialize with real auth service in next frame
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _initializeGroupProvider(groupProvider);
          });
          
          return groupProvider;
        },
      ),
      
      // Session provider
      ChangeNotifierProvider<SessionProvider>(
        create: (context) {
          // Create with empty service first
          final sessionProvider = SessionProvider(SessionService(AuthService.empty()));
          
          // Initialize with real auth service in next frame
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _initializeSessionProvider(sessionProvider);
          });
          
          return sessionProvider;
        },
      ),
    ];
  }
  
  // Helper method to initialize LeaderProvider
  static Future<void> _initializeLeaderProvider(LeaderProvider provider) async {
    try {
      // Wait for auth service to be ready
      final authService = await AuthService.create();
      if (authService.token == null) {
        debugPrint('No auth token available for LeaderProvider');
        return;
      }
      
      final leaderService = LeaderService(authService);
      provider.updateService(leaderService);
      
      // Use a microtask to avoid setState during build
      Future.microtask(() async {
        // Add a small delay to ensure build is complete
        await Future.delayed(Duration.zero);
        provider.refreshAllData();
      });
    } catch (e) {
      debugPrint('Error initializing LeaderProvider: $e');
    }
  }
  
  // Helper method to initialize GroupProvider
  static Future<void> _initializeGroupProvider(GroupProvider provider) async {
    try {
      // Wait for auth service to be ready
      final authService = await AuthService.create();
      if (authService.token == null) {
        debugPrint('No auth token available for GroupProvider');
        return;
      }
      
      debugPrint('Initializing GroupProvider with auth token');
      final groupService = GroupService(authService);
      provider.updateService(groupService);
      
      // Use a microtask to avoid setState during build
      Future.microtask(() async {
        try {
          // Add a small delay to ensure build is complete
          await Future.delayed(Duration.zero);
          
          // Fetch study groups with retry logic
          const maxRetries = 3;
          for (var attempt = 1; attempt <= maxRetries; attempt++) {
            try {
              debugPrint('Attempting to fetch study groups (attempt $attempt)');
              await provider.fetchMyStudyGroups();
              
              // If successful, break out of retry loop
              if (provider.studyGroups != null) {
                debugPrint('Successfully fetched ${provider.studyGroups!.length} study groups');
                break;
              } else {
                debugPrint('Study groups is still null after fetch, retrying...');
                await Future.delayed(const Duration(milliseconds: 500));
              }
            } catch (retryError) {
              debugPrint('Error fetching study groups on attempt $attempt: $retryError');
              
              // If this is the last attempt, rethrow the error
              if (attempt == maxRetries) rethrow;
              
              // Otherwise, wait before retrying
              await Future.delayed(const Duration(milliseconds: 500));
            }
          }
        } catch (innerError) {
          debugPrint('Failed to fetch study groups after retries: $innerError');
        }
      });
    } catch (e) {
      debugPrint('Error initializing GroupProvider: $e');
    }
  }
  
  // Helper method to initialize SessionProvider
  static Future<void> _initializeSessionProvider(SessionProvider provider) async {
    try {
      // Wait for auth service to be ready
      final authService = await AuthService.create();
      if (authService.token == null) {
        debugPrint('No auth token available for SessionProvider');
        return;
      }
      
      debugPrint('Initializing SessionProvider with auth token');
      final sessionService = SessionService(authService);
      provider.updateService(sessionService);
      
      // Use a microtask to avoid setState during build
      Future.microtask(() async {
        try {
          // Add a small delay to ensure build is complete
          await Future.delayed(Duration.zero);
          
          debugPrint('Attempting to fetch upcoming sessions');
          await provider.fetchUpcomingSessions();
          debugPrint('Upcoming sessions count: ${provider.upcomingSessions.length}');
        } catch (e) {
          debugPrint('Error fetching upcoming sessions: $e');
        }
      });
    } catch (e) {
      debugPrint('Error initializing SessionProvider: $e');
    }
  }
} 