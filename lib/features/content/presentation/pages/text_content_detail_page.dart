import 'package:flutter/material.dart';
import 'package:client/core/network/api_client.dart';

class TextContentDetailPage extends StatefulWidget {
  final String id;
  final String name;

  const TextContentDetailPage({super.key, required this.id, required this.name});

  @override
  State<TextContentDetailPage> createState() => _TextContentDetailPageState();
}

class _TextContentDetailPageState extends State<TextContentDetailPage> {
  bool _isLoading = true;
  String _text = '';
  String _description = '';

  @override
  void initState() {
    super.initState();
    _fetchContentDetail();
  }

  Future<void> _fetchContentDetail() async {
    try {
      final response = await dio.get('/api/content/content/${widget.id}');
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = response.data;
        setState(() {
          _text = data['text'] ?? 'No content available.';
          _description = data['description'] ?? '';
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _text = 'Failed to load content details.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _text = 'Error fetching content: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_description.isNotEmpty) ...[
                    Text(
                      _description,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey[700],
                          ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    _text,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
    );
  }
}
