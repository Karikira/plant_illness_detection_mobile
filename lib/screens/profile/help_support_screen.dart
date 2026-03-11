import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: Colors.green[600],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHelpCard(
            context,
            icon: Icons.question_answer,
            title: 'FAQs',
            subtitle: 'Frequently Asked Questions',
            onTap: () {
              _showFAQs(context);
            },
          ),
          const SizedBox(height: 12),
          _buildHelpCard(
            context,
            icon: Icons.email,
            title: 'Contact Us',
            subtitle: 'support@plantdetector.com',
            onTap: () {
              // Just show email in dialog instead
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Contact Us'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Email us at:'),
                      const SizedBox(height: 8),
                      SelectableText(
                        'support@plantdetector.com',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[600],
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildHelpCard(
            context,
            icon: Icons.book,
            title: 'User Guide',
            subtitle: 'How to use the app',
            onTap: () {
              _showUserGuide(context);
            },
          ),
          const SizedBox(height: 12),
          _buildHelpCard(
            context,
            icon: Icons.bug_report,
            title: 'Report a Bug',
            subtitle: 'Help us improve',
            onTap: () {
              _showReportBugDialog(context);
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildHelpCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.green[600]),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
  
  void _showFAQs(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('FAQs'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Q: How accurate is the detection?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('A: Our AI model has 90%+ accuracy for common plant diseases.'),
              SizedBox(height: 16),
              Text(
                'Q: Can I use photos from my gallery?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('A: Yes! You can either take a photo or select from gallery.'),
              SizedBox(height: 16),
              Text(
                'Q: Is my data private?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('A: Absolutely! We use Firebase security rules to protect your data.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  void _showUserGuide(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('User Guide'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('1. Tap the camera button to start'),
              SizedBox(height: 8),
              Text('2. Take or select a clear photo of the affected plant'),
              SizedBox(height: 8),
              Text('3. Wait for AI analysis (5-30 seconds)'),
              SizedBox(height: 8),
              Text('4. View detection results with treatment advice'),
              SizedBox(height: 8),
              Text('5. Check history to see past detections'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
  
  void _showReportBugDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report a Bug'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Describe the issue you encountered...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Thank you for your feedback!')),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}