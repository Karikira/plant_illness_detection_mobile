import 'dart:io';
import 'package:flutter/foundation.dart';

/// Environment configuration for different build flavors
enum Environment { development, staging, production }

class AppConfig {
  static const Environment _environment = Environment.development;

  // Base URLs for different environments
  static const String _devApiUrl = 'http://localhost:8000';
  static const String _devApiUrlAndroidEmulator = 'http://10.0.2.2:8000';
  static const String _stagingApiUrl = 'https://api-staging.yourdomain.com';
  static const String _prodApiUrl = 'https://api.yourdomain.com';

  // Firebase project IDs
  static const String _devFirebaseProject = 'plant-42a4a';
  static const String _stagingFirebaseProject = 'plant-staging';
  static const String _prodFirebaseProject = 'plant-production';

  // Feature flags
  static const bool enableAnalytics = false;
  static const bool enableCrashReporting = false;
  static const bool enableOfflineMode = true;
  static const bool enableDebugLogs = true;

  /// Get the current environment
  static Environment get environment => _environment;

  /// Get API base URL based on platform and environment
  static String get apiBaseUrl {
    switch (_environment) {
      case Environment.development:
        // Use emulator URL for Android, localhost for others
        if (Platform.isAndroid) {
          return _devApiUrlAndroidEmulator;
        }
        return _devApiUrl;
      case Environment.staging:
        return _stagingApiUrl;
      case Environment.production:
        return _prodApiUrl;
    }
  }

  /// Get Firebase project ID
  static String get firebaseProjectId {
    switch (_environment) {
      case Environment.development:
        return _devFirebaseProject;
      case Environment.staging:
        return _stagingFirebaseProject;
      case Environment.production:
        return _prodFirebaseProject;
    }
  }

  /// Check if running in debug mode
  static bool get isDebug => _environment == Environment.development;

  /// Check if running in production
  static bool get isProduction => _environment == Environment.production;

  /// Get environment display name
  static String get environmentName {
    switch (_environment) {
      case Environment.development:
        return 'Development';
      case Environment.staging:
        return 'Staging';
      case Environment.production:
        return 'Production';
    }
  }

  /// API configuration
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration apiRetryDelay = Duration(seconds: 2);
  static const int apiMaxRetries = 3;

  /// Firestore configuration
  static const bool firestoreOfflinePersistenceEnabled = true;
  static const int firestoreCacheSizeBytes = 100 * 1024 * 1024; // 100MB

  /// App version info
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;

  /// Print environment info (for development)
  static void printInfo() {
    if (isDebug) {
      debugPrint('=== App Configuration ===');
      debugPrint('Environment: $environmentName');
      debugPrint('API URL: $apiBaseUrl');
      debugPrint('Firebase Project: $firebaseProjectId');
      debugPrint('Version: $appVersion+$buildNumber');
      debugPrint('========================');
    }
  }
}
