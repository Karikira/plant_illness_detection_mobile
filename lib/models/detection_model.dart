import 'package:cloud_firestore/cloud_firestore.dart';

class DetectionModel {
  final String detectionId;
  final String userId;
  final String plantName;
  final String illness;
  final String treatment;
  final double confidenceScore;
  final String imageUrl;
  final Map<String, dynamic> aiResultJson;
  final String status;
  final DateTime createdAt;
  final String? prevention; // Optional prevention tips

  DetectionModel({
    required this.detectionId,
    required this.userId,
    required this.plantName,
    required this.illness,
    required this.treatment,
    required this.confidenceScore,
    required this.imageUrl,
    required this.aiResultJson,
    required this.status,
    required this.createdAt,
    this.prevention,
  });

  // Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'plantName': plantName,
      'illness': illness,
      'treatment': treatment,
      'confidenceScore': confidenceScore,
      'imageUrl': imageUrl,
      'aiResultJson': aiResultJson,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'prevention': prevention,
    };
  }

  // Create from Firestore document
  factory DetectionModel.fromMap(Map<String, dynamic> map, String documentId) {
    return DetectionModel(
      detectionId: documentId,
      userId: map['userId'] ?? '',
      plantName: map['plantName'] ?? '',
      illness: map['illness'] ?? '',
      treatment: map['treatment'] ?? '',
      confidenceScore: (map['confidenceScore'] ?? 0.0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      aiResultJson: Map<String, dynamic>.from(map['aiResultJson'] ?? {}),
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      prevention: map['prevention'],
    );
  }

  // Create from API response
  factory DetectionModel.fromApiResponse({
    required String userId,
    required String imageUrl,
    required Map<String, dynamic> apiResponse,
  }) {
    // tolerate various key names the backend might provide
    String plant = apiResponse['name'] ?? apiResponse['plant_name'] ?? '';
    String illness = apiResponse['illness'] ?? apiResponse['disease_name'] ?? '';
    double confidence = 0.0;
    if (apiResponse['confidence'] != null) {
      confidence = (apiResponse['confidence'] as num).toDouble();
    } else if (apiResponse['confidence_score'] != null) {
      confidence = (apiResponse['confidence_score'] as num).toDouble();
    }
    return DetectionModel(
      detectionId: '', // Will be set by Firestore
      userId: userId,
      plantName: plant.isEmpty ? 'Unknown plant' : plant,
      illness: illness.isEmpty ? 'Unknown illness' : illness,
      treatment: apiResponse['treatment'] ?? 'No treatment available',
      confidenceScore: confidence,
      imageUrl: imageUrl,
      aiResultJson: apiResponse,
      status: 'completed',
      createdAt: DateTime.now(),
      prevention: apiResponse['prevention'],
    );
  }
}
