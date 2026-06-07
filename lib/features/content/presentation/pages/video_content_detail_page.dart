import 'package:flutter/material.dart';
import 'package:client/core/network/api_client.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class VideoContentDetailPage extends StatefulWidget {
  final String id;
  final String name;

  const VideoContentDetailPage({super.key, required this.id, required this.name});

  @override
  State<VideoContentDetailPage> createState() => _VideoContentDetailPageState();
}

class _VideoContentDetailPageState extends State<VideoContentDetailPage> {
  bool _isLoading = true;
  String _description = '';
  String? _videoUrl;
  String? _errorMessage;

  late final Player _player = Player();
  late final VideoController _controller = VideoController(_player);

  @override
  void initState() {
    super.initState();
    _fetchContentDetail();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _fetchContentDetail() async {
    try {
      final response = await dio.get('/api/content/content/${widget.id}');
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = response.data;
        final videoUrl = data['videoUrl'] ?? data['hls_url'];
        
        setState(() {
          _description = data['description'] ?? '';
          _videoUrl = videoUrl;
          _isLoading = false;
        });

        if (videoUrl != null) {
          _player.open(Media(videoUrl));
        } else {
          setState(() {
            _errorMessage = 'No video URL found.';
          });
        }
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load video details.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error fetching video content: $e';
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      color: Colors.black,
                      child: _videoUrl != null
                          ? Video(controller: _controller)
                          : Center(
                              child: Text(
                                _errorMessage ?? 'Video not available',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_description.isNotEmpty) ...[
                          Text(
                            _description,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.grey[700],
                                ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (_errorMessage != null && _videoUrl != null)
                          Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
