import 'package:flutter/material.dart';
import '../pages/video_content_detail_page.dart';

class VideoContentCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const VideoContentCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VideoContentDetailPage(
                id: item['_id'].toString(),
                name: item['name'] ?? 'No Name',
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.video_library, color: Colors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item['name'] ?? 'No Name',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              Text(
                item['description'] ?? 'No Description',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8.0),
              if (item['videoUrl'] != null)
                Text(
                  'Video URL: ${item['videoUrl']}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
