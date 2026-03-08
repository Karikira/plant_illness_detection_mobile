import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'app_config.dart';

/// Log levels
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

/// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic originalError;

  ApiException({
    required this.message,
    this.statusCode,
    this.originalError,
  });

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

/// Custom exception for Firebase errors
class FirebaseException implements Exception {
  final String message;
  final dynamic originalError;

  FirebaseException({
    required this.message,
    this.originalError,
  });

  @override
  String toString() => 'FirebaseException: $message';
}

/// Custom exception for validation errors
class ValidationException implements Exception {
  final String message;
  final String? fieldName;

  ValidationException({
    required this.message,
    this.fieldName,
  });

  @override
  String toString() =>
      'ValidationException: $message${fieldName != null ? ' (Field: $fieldName)' : ''}';
}

/// Logger utility
class Logger {
  static const String _tag = 'PlantApp';

  /// Log debug message
  static void debug(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.debug, message, error, stackTrace);
  }

  /// Log info message
  static void info(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.info, message, error, stackTrace);
  }

  /// Log warning message
  static void warning(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.warning, message, error, stackTrace);
  }

  /// Log error message
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.error, message, error, stackTrace);
  }

  /// Log critical error
  static void critical(String message, [dynamic error, StackTrace? stackTrace]) {
    _log(LogLevel.critical, message, error, stackTrace);
  }

  /// Internal logging method
  static void _log(
    LogLevel level,
    String message, [
    dynamic error,
    StackTrace? stackTrace,
  ]) {
    if (!AppConfig.enableDebugLogs && level == LogLevel.debug) {
      return;
    }

    final timestamp = DateTime.now().toIso8601String();
    final levelName = level.toString().split('.').last.toUpperCase();
    final logMessage = '[$timestamp] [$levelName] $_tag: $message';

    // Print to console
    if (kDebugMode) {
      print(logMessage);
      if (error != null) {
        print('Error: $error');
      }
      if (stackTrace != null) {
        print('StackTrace: $stackTrace');
      }
    }

    // Send to developer console
    developer.log(
      message,
      level: level.index,
      name: _tag,
      error: error,
      stackTrace: stackTrace,
    );

    // TODO: Send critical errors to crash reporting service (e.g., Firebase Crashlytics)
    if (level == LogLevel.critical || level == LogLevel.error) {
      _reportError(message, error, stackTrace);
    }
  }

  /// Report errors to external service
  static void _reportError(
    String message,
    dynamic error,
    StackTrace? stackTrace,
  ) {
    // TODO: Implement error reporting to Firebase Crashlytics or similar
    if (AppConfig.enableCrashReporting) {
      // FirebaseCrashlytics.instance.recordError(error, stackTrace);
    }
  }
}

/// Error handler utility
class ErrorHandler {
  /// Handle API errors
  static String handleApiError(dynamic error) {
    if (error is ApiException) {
      Logger.error('API Error: ${error.message} (Status: ${error.statusCode})');
      return error.message;
    } else if (error is Exception) {
      final message = error.toString();
      Logger.error('Exception: $message');
      return _getUserFriendlyMessage(message);
    } else {
      Logger.error('Unknown error: $error');
      return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Handle Firebase errors
  static String handleFirebaseError(dynamic error) {
    if (error is FirebaseException) {
      Logger.error('Firebase Error: ${error.message}');
      return error.message;
    }

    final errorString = error.toString().toLowerCase();

    if (errorString.contains('network')) {
      return 'Network error. Please check your connection.';
    } else if (errorString.contains('permission')) {
      return 'Permission denied. Please check your account settings.';
    } else if (errorString.contains('not found')) {
      return 'Resource not found.';
    } else if (errorString.contains('already exists')) {
      return 'This item already exists.';
    } else {
      Logger.error('Firebase error: $error');
      return 'An error occurred. Please try again.';
    }
  }

  /// Handle validation errors
  static String handleValidationError(ValidationException error) {
    Logger.warning('Validation Error: ${error.message}');
    return error.message;
  }

  /// Get user-friendly error message
  static String _getUserFriendlyMessage(String errorMessage) {
    if (errorMessage.contains('SocketException') ||
        errorMessage.contains('TimeoutException')) {
      return 'Network connection failed. Please check your internet.';
    } else if (errorMessage.contains('FormatException')) {
      return 'Invalid data format received from server.';
    } else if (errorMessage.contains('401') ||
        errorMessage.contains('Unauthorized')) {
      return 'Session expired. Please log in again.';
    } else if (errorMessage.contains('403') || errorMessage.contains('Forbidden')) {
      return 'You do not have permission to perform this action.';
    } else if (errorMessage.contains('404') || errorMessage.contains('Not Found')) {
      return 'The requested resource was not found.';
    } else if (errorMessage.contains('500') || errorMessage.contains('ServerError')) {
      return 'Server error. Please try again later.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}

/// Result wrapper for API calls
class Result<T> {
  final T? data;
  final Exception? error;
  final String? errorMessage;

  Result.success(this.data) : error = null, errorMessage = null;
  Result.failure(this.error, this.errorMessage) : data = null;

  bool get isSuccess => data != null && error == null;
  bool get isFailure => !isSuccess;

  /// Execute callback based on result
  void when({
    required Function(T data) onSuccess,
    required Function(Exception error, String? message) onFailure,
  }) {
    if (isSuccess) {
      onSuccess(data as T);
    } else {
      onFailure(error!, errorMessage);
    }
  }
}
