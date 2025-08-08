import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

class Config {
  static String get apiBaseUrl {
    if (kDebugMode) {
      // For iOS Simulator
      if (Platform.isIOS) {
        // Try multiple URL formats for iOS
        return 'http://localhost:6000/api';
      }
      // For Android Emulator
      return 'http://10.0.2.2:6000/api';
    }
    // Production URL
    return 'https://your-production-url.com/api';
  }

  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds

  static void logApiUrl() {
    if (kDebugMode) {
      print('API Base URL: $apiBaseUrl');
      print('Platform: ${Platform.operatingSystem}');
      print('Platform version: ${Platform.operatingSystemVersion}');
      print('Is iOS: ${Platform.isIOS}');
      print('Is Android: ${Platform.isAndroid}');
    }
  }
} 