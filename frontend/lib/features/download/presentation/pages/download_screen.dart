import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Download Screen Placeholder
/// Provides the entry point for download-related features.
class DownloadScreen extends StatelessWidget {
  const DownloadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Download'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.download,
              size: 72,
              color: AppColors.primaryNavy,
            ),
            const SizedBox(height: 24),
            Text(
              'Download feature coming soon',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.primaryNavy,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'This screen is reserved for secure file extraction and steganography retrieval.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
