import 'package:flutter/foundation.dart';
import 'dart:io';
import '../models/detection_model.dart';
import '../services/api_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class DetectionProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  DetectionModel? _currentDetection;
  List<DetectionModel> _detections = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  DetectionModel? get currentDetection => _currentDetection;
  List<DetectionModel> get detections => _detections;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  /// Detect plant illness from an image file
  Future<bool> detectPlantIllness(
    File imageFile,
    String userId,
    String plantName,
  ) async {
    try {
      _setLoading(true);
      _setError(null);

      // Call API to get detection result
      Map<String, dynamic> apiResult = await _apiService.detectPlantIllness(imageFile);

      // Upload image to Firebase Storage
      String? imageUrl = await _storageService.uploadImage(imageFile, userId);

      if (imageUrl == null) {
        throw Exception('Failed to upload image to storage');
      }

      // optionally send record to web backend so its database stays
      // in sync with our Firebase copy.  most backends will expect a
      // simple JSON object with at least `user_id`, `disease_name`,
      // `confidence` and `image_url`; adjust as needed.
      try {
        await _apiService.submitPrediction({
          'user_id': userId,
          'plant_name': plantName,
          'disease_name': apiResult['result']['disease_name'] ?? '',
          'treatment': apiResult['result']['treatment'] ?? '',
          'confidence': apiResult['result']['confidence'] ?? 0.0,
          'image_url': imageUrl,
          'raw': apiResult,
        });
      } catch (e) {
        // ignore failure – backend history is nice to have but shouldn't
        // stop the detection flow.
        if (kDebugMode) debugPrint('Warning: failed to submit prediction: $e');
      }

      // Create detection model
      DetectionModel detection = DetectionModel(
        detectionId: '', // Firestore will generate this
        userId: userId,
        plantName: plantName,
        illness: apiResult['result']['disease_name'] ?? 'Unknown',
        treatment: apiResult['result']['treatment'] ?? 'Consult a specialist',
        confidenceScore: (apiResult['result']['confidence'] as num?)?.toDouble() ?? 0.0,
        imageUrl: imageUrl,
        aiResultJson: apiResult,
        status: 'confirmed',
        createdAt: DateTime.now(),
        prevention: apiResult['result']['prevention'],
      );

      // Save to Firestore
      String detectionId = await _firestoreService.createDetection(detection);
      detection = DetectionModel(
        detectionId: detectionId,
        userId: detection.userId,
        plantName: detection.plantName,
        illness: detection.illness,
        treatment: detection.treatment,
        confidenceScore: detection.confidenceScore,
        imageUrl: detection.imageUrl,
        aiResultJson: detection.aiResultJson,
        status: detection.status,
        createdAt: detection.createdAt,
        prevention: detection.prevention,
      );

      _currentDetection = detection;
      _detections.insert(0, detection);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Detection failed: $e');
      _setLoading(false);
      return false;
    }
  }

  /// Load all detections for a user
  Future<void> loadUserDetections(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      _detections = await _firestoreService.getUserDetections(userId);
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load detections: $e');
      _setLoading(false);
    }
  }

  /// Get a specific detection by ID
  Future<void> getDetectionById(String detectionId) async {
    try {
      _setLoading(true);
      _setError(null);

      DetectionModel? detection = await _firestoreService.getDetection(detectionId);
      if (detection != null) {
        _currentDetection = detection;
      } else {
        _setError('Detection not found');
      }
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load detection: $e');
      _setLoading(false);
    }
  }

  /// Delete a detection
  Future<bool> deleteDetection(String detectionId, String imageUrl) async {
    try {
      _setLoading(true);

      // Delete from Firestore
      await _firestoreService.deleteDetection(detectionId);

      // Delete image from Storage
      await _storageService.deleteImage(imageUrl);

      _detections.removeWhere((d) => d.detectionId == detectionId);
      if (_currentDetection?.detectionId == detectionId) {
        _currentDetection = null;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to delete detection: $e');
      _setLoading(false);
      return false;
    }
  }

  /// Clear current detection
  void clearCurrentDetection() {
    _currentDetection = null;
    _setError(null);
    notifyListeners();
  }

  /// Clear all detections
  void clearAllDetections() {
    _detections.clear();
    _currentDetection = null;
    _setError(null);
    notifyListeners();
  }
}
