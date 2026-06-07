import 'package:flutter/material.dart';
import '../pages/text_content_detail_page.dart';

class TextContentCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const TextContentCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: InkWell(
        onTap: () {
          if (item['_id'] != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TextContentDetailPage(
                  id: item['_id'],
                  name: item['name'] ?? 'Detail',
                ),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.text_fields, color: Colors.blue),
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
            ],
          ),
        ),
      ),
    );
  }
}
