import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class ApiService {
  // ===== CONFIG - CHANGE THIS TO YOUR SERVER ADDRESS =====
  final String baseUrl = 'http://localhost:8000';
  // For development: http://192.168.x.x:8000
  // For production: https://yourdomain.com
  // ======================================================

  // ===== REGISTER USER =====
  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Registration failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // ===== LOGIN USER =====
  Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login failed: Invalid credentials');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // ===== PREDICT DISEASE (Main Feature) =====
  Future<Map<String, dynamic>> predictDisease(File imageFile) async {
    try {
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/predict'),
      );

      // Add image file to request
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      // Send request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['result'];
      } else {
        throw Exception('Prediction failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error or invalid image: $e');
    }
  }

  // ===== GET PREDICTION HISTORY =====
  Future<List<dynamic>> getPredictionHistory(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/history/$userId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch history: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
