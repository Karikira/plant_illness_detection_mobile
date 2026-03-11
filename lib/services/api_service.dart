// ============================================================================
// API_SERVICE.DART - FastAPI Integration Service
// ============================================================================
// This file handles all communication with your FastAPI backend server
// ============================================================================

import 'dart:io';
import 'package:dio/dio.dart';

class ApiService {
  // Dio: Advanced HTTP client for making API requests
  // Provides better error handling, interceptors, and file upload support
  late Dio _dio;

  // ==========================================================================
  // ⚠️ CONFIGURATION - UPDATE THESE BEFORE USING REAL API
  // ==========================================================================
  
  /// Base URL used when nobody provides a value.  This helper makes the
  /// "localhost vs emulator" distinction for you so the common
  /// "Connection refused" problem on Android goes away.
  ///
  /// - `http://localhost:8000` works on iOS, web and physical devices when
  ///   the server is reachable at that address.
  /// - Android emulator needs `10.0.2.2` instead of `localhost`.
  static const String _kLocalhost = 'http://localhost:8000';
  static const String _kAndroidEmulator = 'http://10.0.2.2:8000';

  /// Path constants for each route exposed by the backend.  Keep these in
  /// sync with your FastAPI implementation.
  static const String _kRegisterPath = '/register';
  static const String _kLoginPath = '/login';
  static const String _kPredictPath = '/predict';
  static const String _kHistoryPath = '/history';
  static const String _kDetectionsPath = '/detections';

  /// Field name for the uploaded image (multipart form).
  static const String IMAGE_FIELD_NAME = 'file';

  /// Compute a default base URL based on the current platform.  You may
  /// still override it by passing `baseUrl` to the constructor or by
  /// calling `updateBaseUrl` later.
  static String get _defaultBaseUrl {
    if (Platform.isAndroid) {
      return _kAndroidEmulator;
    }
    return _kLocalhost;
  }

  // ==========================================================================
  // CONSTRUCTOR - Initializes HTTP Client
  // ==========================================================================
  ApiService({String? baseUrl}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? _defaultBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );
  }

  /// Send an image to the backend and return a normalized result map.
  ///
  /// Throws an [Exception] if the request fails; callers should catch the
  /// exception and display an error message to the user.
  Future<Map<String, dynamic>> detectPlantIllness(File imageFile) async {
    try {
      // prepare the multipart form data
      FormData formData = FormData.fromMap({
        IMAGE_FIELD_NAME: await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.path.split(Platform.pathSeparator).last,
        ),
      });

      Response response = await _dio.post(
        _kPredictPath,
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200) {
        // the backend may wrap the payload in a `result` field or return it
        // directly, so normalize both cases.
        Map<String, dynamic> raw;
        if (response.data is Map && response.data.containsKey('result')) {
          raw = Map<String, dynamic>.from(response.data['result']);
        } else if (response.data is Map) {
          raw = Map<String, dynamic>.from(response.data);
        } else {
          throw Exception('Unexpected API response format');
        }

        return _normalizePrediction(raw);
      } else {
        throw Exception('Server returned ${response.statusCode}');
      }
    } on DioException catch (e) {
      String message = 'Network error: ${e.message}';
      if (e.response != null) {
        message += ' (${e.response?.statusCode})';
      }
      throw Exception(message);
    } catch (e) {
      rethrow;
    }
  }

  /// Register a new user on the backend.  The API currently returns a simple
  /// `{ "message": "Registration successful" }` object when the call
  /// succeeds.  Any non-200 status code is treated as an error.
  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    Response response = await _dio.post(_kRegisterPath, data: {
      'name': name,
      'email': email,
      'password': password,
    });

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(response.data);
    } else {
      throw Exception('Registration failed: ${response.data}');
    }
  }

  /// Authenticate with email/password.  Throws if credentials are invalid or
  /// the server is unreachable.
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    Response response = await _dio.post(_kLoginPath, data: {
      'email': email,
      'password': password,
    });

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(response.data);
    } else {
      throw Exception('Login failed: ${response.data}');
    }
  }

  /// Retrieve the prediction history from the backend.  Returns a raw list of
  /// maps – it is up to the caller to convert into models if desired.
  /// Retrieve the prediction history for a specific user from the backend.
  ///
  /// The web API uses a path parameter, e.g. `/history/{user_id}`.  Passing the
  /// userId here ensures we only receive that user’s records.  If you call with
  /// a null or empty id the request will still be made to `/history/` which some
  /// server implementations may reject.
  Future<List<dynamic>> getPredictionHistory(String userId) async {
    final String path = '$_kHistoryPath/$userId';
    Response response = await _dio.get(path);
    if (response.statusCode == 200) {
      if (response.data is List) {
        return List<dynamic>.from(response.data);
      } else {
        throw Exception('Unexpected history format');
      }
    } else {
      throw Exception('Failed to fetch history: ${response.statusCode}');
    }
  }

  /// Send a new prediction record to the backend.
  ///
  /// The map should contain whatever fields your web service expects
  /// (e.g. `user_id`, `disease_name`, `confidence`, `image_url`, etc.).
  /// This posts to the `/detections` endpoint as defined in the API guide.
  Future<void> submitPrediction(Map<String, dynamic> record) async {
    Response response = await _dio.post(_kDetectionsPath, data: record);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to submit prediction: ${response.statusCode}');
    }
  }

  /// Internal helper that maps whatever the backend returned into the shape
  /// our models expect.  The server may send `disease_name` instead of
  /// `illness`, or wrap the result in additional keys; this guarantees the
  /// returned map always contains the familiar field names.
  Map<String, dynamic> _normalizePrediction(Map<String, dynamic> raw) {
    final Map<String, dynamic> normalized = {};
    normalized['name'] = raw['name'] ?? raw['plant_name'] ?? '';
    normalized['illness'] = raw['illness'] ?? raw['disease_name'] ?? '';
    normalized['treatment'] = raw['treatment'] ?? '';
    normalized['confidence'] = raw['confidence'] ?? raw['confidence_score'] ?? 0.0;
    normalized['prevention'] = raw['prevention'];
    return normalized;
  }

  /// Test API connectivity (calls `/health` by default).  Useful for
  /// showing a quick status message or debugging CORS/network issues.
  Future<bool> testConnection() async {
    try {
      Response response = await _dio.get('/health');
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Update API configuration
  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
  }

  /// Add authentication token
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }
}

/// 📝 INTEGRATION INSTRUCTIONS:
/// 
/// 1. By default the service uses `_defaultBaseUrl`, which resolves to
///    `http://localhost:8000` on most platforms and `http://10.0.2.2:8000`
///    on Android emulator. Override by providing `baseUrl` to the
///    constructor or calling `updateBaseUrl()` at runtime.
/// 2. Ensure the path constants (`_kRegisterPath`, `_kPredictPath`, etc.)
///    match your FastAPI routes.
/// 3. `IMAGE_FIELD_NAME` should match the parameter name in the FastAPI
///    handler (usually `file` or `image`).
/// 4. When your backend is ready remove the simulated/mock code in
///    `detectPlantIllness`.
/// 5. Test each endpoint (see `testConnection`) before shipping.
/// 
/// Example usage in your app:
/// ```dart
/// ApiService apiService = ApiService();
/// Map<String, dynamic>? result = await apiService.detectPlantIllness(imageFile);
/// if (result != null) {
///   print('Plant: ${result['name']}');
///   print('Illness: ${result['illness']}');
///   print('Treatment: ${result['treatment']}');
/// }
/// ```
