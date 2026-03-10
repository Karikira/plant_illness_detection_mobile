import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../../models/detection_model.dart';
import '../../utils/app_theme.dart';
import '../detection/detection_result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<void> _initialFuture;

  @override
  void initState() {
    super.initState();
    _initialFuture = _syncAndLoad();
  }

  Future<void> _syncAndLoad() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final historyProv = Provider.of<HistoryProvider>(context, listen: false);
    final userId = authProvider.firebaseUser?.uid;
    if (userId != null) {
      await historyProv.loadUserHistory(userId); // includes web sync
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initialFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final authProvider = Provider.of<AuthProvider>(context);
        final historyProv = Provider.of<HistoryProvider>(context);
        final userId = authProvider.firebaseUser?.uid;

        if (userId == null) {
          return const Scaffold(
            body: Center(child: Text('Please log in')),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Detection History')),
          body: historyProv.isLoading
              ? const Center(child: CircularProgressIndicator())
              : historyProv.errorMessage != null
                  ? Center(child: Text('Error: ${historyProv.errorMessage}'))
                  : historyProv.filteredDetections.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.history,
                                size: 80,
                                color: AppTheme.textSecondary.withValues(alpha: 0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No detections yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  color:
                                      AppTheme.textSecondary.withValues(alpha: 0.6),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text('Start by detecting your first plant!'),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: historyProv.filteredDetections.length,
                          itemBuilder: (context, index) {
                            final detection =
                                historyProv.filteredDetections[index];
                            return _HistoryCard(detection: detection);
                          },
                        ),
        );
      },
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
                        color: AppTheme.errorRed.withValues(alpha: 0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat('MMM dd, yyyy').format(detection.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary.withValues(alpha: 0.6),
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
