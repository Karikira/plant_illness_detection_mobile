import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/detection_model.dart';
import '../../utils/app_theme.dart';
import '../detection/detection_result_screen.dart';
import '../../services/api_service.dart';

// helper used when Firestore doesn't return any entries
Future<List<DetectionModel>> _fetchApiHistory(String userId) async {
  try {
    final raw = await ApiService().getPredictionHistory();
    return raw.map((item) {
      // each `item` is expected to be a map similar to docs
      final map = item is Map ? Map<String, dynamic>.from(item) : <String, dynamic>{};
      return DetectionModel.fromApiResponse(
        userId: userId,
        imageUrl: map['image_url'] ?? '',
        apiResponse: map,
      );
    }).toList();
  } catch (e) {
    // bubble error up to caller
    rethrow;
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.firebaseUser?.uid;

    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detection History'),
      ),
      body: StreamBuilder<List<DetectionModel>>(
        stream: FirestoreService().streamUserDetections(userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final detections = snapshot.data ?? [];

          if (detections.isEmpty) {
            // fallback to API history if Firestore is empty
            return FutureBuilder<List<DetectionModel>>(
              future: _fetchApiHistory(userId),
              builder: (context, apiSnapshot) {
                if (apiSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (apiSnapshot.hasError) {
                  return Center(child: Text('Error: ${apiSnapshot.error}'));
                }
                final apiList = apiSnapshot.data ?? [];
                if (apiList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history,
                          size: 80,
                          color: AppTheme.textSecondary.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No detections yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppTheme.textSecondary.withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text('Start by detecting your first plant!'),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: apiList.length,
                  itemBuilder: (context, index) {
                    return _HistoryCard(detection: apiList[index]);
                  },
                );
              },
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: detections.length,
            itemBuilder: (context, index) {
              final detection = detections[index];
              return _HistoryCard(detection: detection);
            },
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final DetectionModel detection;

  const _HistoryCard({required this.detection});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetectionResultScreen(detection: detection),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: detection.imageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey[200],
                    child: const Icon(Icons.error),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detection.plantName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detection.illness,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.errorRed.withOpacity(0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat('MMM dd, yyyy').format(detection.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
