import 'package:flutter/material.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DetectionProcessingScreen extends StatefulWidget {
  final File imageFile;
  
  const DetectionProcessingScreen({
    Key? key,
    required this.imageFile,
  }) : super(key: key);

  @override
  State<DetectionProcessingScreen> createState() => _DetectionProcessingScreenState();
}

class _DetectionProcessingScreenState extends State<DetectionProcessingScreen> {
  bool _isProcessing = true;
  Map<String, dynamic>? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _processImage();
  }

  Future<void> _processImage() async {
    try {
      // Simulate AI processing with mock data
      await Future.delayed(Duration(seconds: 3));
      
      // Mock detection result
      final mockResult = {
        'plantName': 'Tomato Plant',
        'illness': 'Early Blight',
        'treatment': 'Apply copper-based fungicide every 7-10 days. Remove infected leaves and improve air circulation around the plant.',
        'prevention': 'Practice 3-year crop rotation. Maintain proper plant spacing (2-3 feet apart). Apply mulch to prevent soil splash. Water at the base of plants to keep foliage dry.',
        'confidence': 0.92,
      };
      
      // Save to Firestore
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('detections').add({
          'userId': user.uid,
          'plantName': mockResult['plantName'],
          'illness': mockResult['illness'],
          'treatment': mockResult['treatment'],
          'prevention': mockResult['prevention'],
          'confidenceScore': mockResult['confidence'],
          'imageUrl': 'local_file', // In real app, upload to Firebase Storage
          'status': 'completed',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      
      setState(() {
        _result = mockResult;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detection Results'),
        backgroundColor: Colors.green[600],
      ),
      body: _isProcessing
          ? _buildLoadingView()
          : _error != null
              ? _buildErrorView()
              : _buildResultView(),
    );
  }

  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.green[600]),
          SizedBox(height: 24),
          Text(
            'Analyzing plant...',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8),
          Text(
            'This may take a few seconds',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: Colors.red),
          SizedBox(height: 16),
          Text(
            'Detection Failed',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              _error ?? 'Unknown error',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultView() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Container(
            width: double.infinity,
            height: 300,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: FileImage(widget.imageFile),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          SizedBox(height: 24),
          
          // Plant Info
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoCard(
                  icon: Icons.eco,
                  title: 'Plant Identified',
                  content: _result!['plantName'],
                  color: Colors.green,
                ),
                
                SizedBox(height: 16),
                
                _buildInfoCard(
                  icon: Icons.bug_report,
                  title: 'Detected Illness',
                  content: _result!['illness'],
                  color: Colors.red,
                ),
                
                SizedBox(height: 16),
                
                _buildInfoCard(
                  icon: Icons.medical_services,
                  title: 'Treatment',
                  content: _result!['treatment'],
                  color: Colors.blue,
                ),
                
                SizedBox(height: 16),
                
                _buildInfoCard(
                  icon: Icons.shield,
                  title: 'Prevention Tips',
                  content: _result!['prevention'],
                  color: Colors.orange,
                ),
                
                SizedBox(height: 24),
                
                // Back Button
                ElevatedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    minimumSize: Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('Back to Home'),
                ),
                
                SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}