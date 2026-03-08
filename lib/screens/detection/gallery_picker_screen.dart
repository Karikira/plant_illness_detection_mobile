import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../services/storage_service.dart';
import '../../services/firestore_service.dart';
import '../../models/detection_model.dart';
import '../../utils/app_theme.dart';
import 'detection_result_screen.dart';

class GalleryPickerScreen extends StatefulWidget {
  const GalleryPickerScreen({super.key});

  @override
  State<GalleryPickerScreen> createState() => _GalleryPickerScreenState();
}

class _GalleryPickerScreenState extends State<GalleryPickerScreen> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _pickImage();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        await _processImage(File(image.path));
      } else {
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _processImage(File imageFile) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.firebaseUser?.uid;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to continue'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      Navigator.pop(context);
      return;
    }

    // Show loading dialog
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Analyzing plant...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Upload image to Firebase Storage
      final storageService = StorageService();
      final imageUrl = await storageService.uploadImage(imageFile, userId);

      if (imageUrl == null) {
        throw Exception('Failed to upload image');
      }

      // Call API for detection (throws on error)
      final apiService = ApiService();
      final apiResult = await apiService.detectPlantIllness(imageFile);

      // Save to Firestore
      final detection = DetectionModel.fromApiResponse(
        userId: userId,
        imageUrl: imageUrl,
        apiResponse: apiResult,
      );

      final firestoreService = FirestoreService();
      final detectionId = await firestoreService.createDetection(detection);

      // Navigate to results
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => DetectionResultScreen(
            detection: detection.copyWith(detectionId: detectionId),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      Navigator.of(context).pop(); // Go back
      Navigator.of(context).pop(); // Go back
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

// Extension
extension DetectionModelExtension on DetectionModel {
  DetectionModel copyWith({String? detectionId}) {
    return DetectionModel(
      detectionId: detectionId ?? this.detectionId,
      userId: userId,
      plantName: plantName,
      illness: illness,
      treatment: treatment,
      confidenceScore: confidenceScore,
      imageUrl: imageUrl,
      aiResultJson: aiResultJson,
      status: status,
      createdAt: createdAt,
      prevention: prevention,
    );
  }
}
