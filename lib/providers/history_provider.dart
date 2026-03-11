import 'package:flutter/foundation.dart';
import '../models/detection_model.dart';
import '../services/firestore_service.dart';
import '../services/api_service.dart';

class HistoryProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<DetectionModel> _allDetections = [];
  List<DetectionModel> _filteredDetections = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedIllness = ''; // Filter by illness type
  DateTime? _selectedDate; // Filter by date
  int _detectionCount = 0;

  // Getters
  List<DetectionModel> get allDetections => _allDetections;
  List<DetectionModel> get filteredDetections => _filteredDetections;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedIllness => _selectedIllness;
  DateTime? get selectedDate => _selectedDate;
  int get detectionCount => _detectionCount;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _applyFilters() {
    _filteredDetections = _allDetections.where((detection) {
      // Search by plant name or illness
      if (_searchQuery.isNotEmpty) {
        if (!detection.plantName.toLowerCase().contains(_searchQuery.toLowerCase()) &&
            !detection.illness.toLowerCase().contains(_searchQuery.toLowerCase())) {
          return false;
        }
      }

      // Filter by illness
      if (_selectedIllness.isNotEmpty && detection.illness != _selectedIllness) {
        return false;
      }

      // Filter by date (same day)
      if (_selectedDate != null) {
        final detectionDate = detection.createdAt;
        if (detectionDate.year != _selectedDate!.year ||
            detectionDate.month != _selectedDate!.month ||
            detectionDate.day != _selectedDate!.day) {
          return false;
        }
      }

      return true;
    }).toList();

    notifyListeners();
  }

  /// Load all detections for a user.
  ///
  /// If [syncWeb] is true (default) we will first pull the history from the
  /// web backend and merge any missing entries into Firestore before loading
  /// the local collection.  This keeps mobile and web history in sync.
  Future<void> loadUserHistory(String userId, {bool syncWeb = true}) async {
    if (syncWeb) {
      await syncWithWeb(userId);
    }

    try {
      _setLoading(true);
      _setError(null);

      _allDetections = await _firestoreService.getUserDetections(userId);
      _detectionCount = _allDetections.length;
      _applyFilters();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load history: $e');
      _setLoading(false);
    }
  }

  /// Fetch history list from web API and insert any records not already
  /// present in Firestore.  Does not clear existing data; duplicates are
  /// detected by comparing the raw API JSON.
  Future<void> syncWithWeb(String userId) async {
    try {
      final rawList = await ApiService().getPredictionHistory(userId);
      for (var item in rawList) {
        final map = item is Map ? Map<String, dynamic>.from(item) : <String, dynamic>{};
        final detection = DetectionModel.fromApiResponse(
          userId: userId,
          imageUrl: map['image_url'] ?? '',
          apiResponse: map,
        );
        bool exists = _allDetections.any((d) =>
            mapEquals(d.aiResultJson, detection.aiResultJson));
        if (!exists) {
          await _firestoreService.createDetection(detection);
        }
      }
      // reload local list after syncing
      _allDetections = await _firestoreService.getUserDetections(userId);
      _detectionCount = _allDetections.length;
      _applyFilters();
    } catch (e) {
      if (kDebugMode) debugPrint('History sync failed: $e');
    }
  }

  /// Get unique illness types from detection history
  List<String> getIllnessTypes() {
    final illnesses = <String>{};
    for (var detection in _allDetections) {
      illnesses.add(detection.illness);
    }
    return illnesses.toList();
  }

  /// Search detection history
  void searchDetections(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  /// Filter by illness type
  void filterByIllness(String illness) {
    _selectedIllness = illness;
    _applyFilters();
  }

  /// Filter by date
  void filterByDate(DateTime date) {
    _selectedDate = date;
    _applyFilters();
  }

  /// Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _selectedIllness = '';
    _selectedDate = null;
    _filteredDetections = List.from(_allDetections);
    notifyListeners();
  }

  /// Get statistics for the user
  Map<String, dynamic> getStatistics() {
    if (_allDetections.isEmpty) {
      return {
        'totalDetections': 0,
        'highConfidenceDetections': 0,
        'mostCommonIllness': 'N/A',
        'averageConfidence': 0.0,
      };
    }

    final highConfidenceCount =
        _allDetections.where((d) => d.confidenceScore >= 0.8).length;
    final illnessCounts = <String, int>{};

    for (var detection in _allDetections) {
      illnessCounts[detection.illness] =
          (illnessCounts[detection.illness] ?? 0) + 1;
    }

    String mostCommonIllness = illnessCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    final averageConfidence =
        _allDetections.reduce((a, b) => DetectionModel(
              detectionId: '',
              userId: '',
              plantName: '',
              illness: '',
              treatment: '',
              confidenceScore: a.confidenceScore + b.confidenceScore,
              imageUrl: '',
              aiResultJson: {},
              status: '',
              createdAt: DateTime.now(),
            ))
            .confidenceScore /
        _allDetections.length;

    return {
      'totalDetections': _allDetections.length,
      'highConfidenceDetections': highConfidenceCount,
      'mostCommonIllness': mostCommonIllness,
      'averageConfidence': averageConfidence,
    };
  }

  /// Get detections sorted by date (ascending or descending)
  List<DetectionModel> getSortedDetections({bool ascending = false}) {
    List<DetectionModel> sorted = List.from(_filteredDetections);
    sorted.sort((a, b) {
      return ascending
          ? a.createdAt.compareTo(b.createdAt)
          : b.createdAt.compareTo(a.createdAt);
    });
    return sorted;
  }

  /// Get detections sorted by confidence score
  List<DetectionModel> getSortedByConfidence({bool ascending = false}) {
    List<DetectionModel> sorted = List.from(_filteredDetections);
    sorted.sort((a, b) {
      return ascending
          ? a.confidenceScore.compareTo(b.confidenceScore)
          : b.confidenceScore.compareTo(a.confidenceScore);
    });
    return sorted;
  }

  /// Stream detections for real-time updates
  Stream<List<DetectionModel>> streamUserHistory(String userId) {
    return _firestoreService.streamUserDetections(userId);
  }

  /// Clear history data
  void clearHistory() {
    _allDetections.clear();
    _filteredDetections.clear();
    _detectionCount = 0;
    _setError(null);
    notifyListeners();
  }
}
