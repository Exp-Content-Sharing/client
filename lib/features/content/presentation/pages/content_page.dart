import 'package:flutter/material.dart';
import 'package:client/core/network/api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'upload_text_page.dart';
import 'upload_video_page.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';
import '../../../auth/presentation/pages/sign_up_page.dart';
import '../widgets/text_content_card.dart';
import '../widgets/video_content_card.dart';

class ContentPage extends StatefulWidget {
  const ContentPage({super.key});

  @override
  State<ContentPage> createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage> {
  int _totalCount = 0;
  int _currentPage = 1;
  int _itemsPerPage = 10;
  String _currentContentType = 'text';
  List<dynamic> _contentItems = [];
  bool _isLoading = true;
  String? _username;
  final _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchInitialData();
  }

  Future<void> _loadUser() async {
    final username = await _storage.read(key: 'username');
    if (mounted) {
      setState(() {
        _username = username;
      });
    }
  }

  Future<void> _logout() async {
    await _storage.deleteAll();
    if (mounted) {
      setState(() {
        _username = null;
      });
    }
  }

  Future<void> _fetchInitialData() async {
    await _fetchTotalCount();
    if (!mounted) return;
    if (_totalCount > 0) {
      await _fetchPageData(1);
    } else {
      setState(() {
        _isLoading = false;
        _contentItems = [];
      });
    }
  }

  Future<void> _fetchTotalCount() async {
    try {
      final response = await dio.get('/api/content/content/count?type=$_currentContentType');
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = response.data;
        setState(() {
          _totalCount = data['count'] ?? 0;
        });
      } else {
        debugPrint('Failed to fetch count: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('Error fetching count: $e');
    }
  }

  Future<void> _fetchPageData(int page) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
    });
    try {
      final seq = (page - 1) * _itemsPerPage;
      final response = await dio.get(
          '/api/content/content/list?type=$_currentContentType&seq=$seq&limit=$_itemsPerPage');
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = response.data;
        setState(() {
          _contentItems = data is List ? data : (data['items'] ?? []);
          _currentPage = page;
          _isLoading = false;
        });
      } else {
        debugPrint('Failed to fetch page data: ${response.statusCode}');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('Error fetching page data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _selectContentType(String type) {
    if (_currentContentType != type) {
      setState(() {
        _currentContentType = type;
        _currentPage = 1;
      });
      _fetchInitialData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = (_totalCount / _itemsPerPage).ceil();

    return Scaffold(
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _fetchInitialData,
        child: _isLoading && _contentItems.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _buildMainContent(totalPages),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Content Browser'),
      centerTitle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      elevation: 0,
      scrolledUnderElevation: 2,
      actions: [
        _buildSettingsMenu(),
        _buildUserMenu(),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSettingsMenu() {
    return PopupMenuButton<int>(
      icon: const Icon(Icons.tune),
      tooltip: 'Filter settings',
      initialValue: _itemsPerPage,
      onSelected: (int newValue) {
        if (newValue != _itemsPerPage) {
          setState(() {
            _itemsPerPage = newValue;
            _currentPage = 1;
          });
          _fetchPageData(1);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          enabled: false,
          child: Text('Items per page', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        ...[5, 10, 20].map((int value) => PopupMenuItem<int>(
              value: value,
              child: Text('$value items'),
            )),
      ],
    );
  }

  Widget _buildUserMenu() {
    if (_username == null) {
      return Row(
        children: [
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SignInPage()),
            ),
            child: const Text('Sign In'),
          ),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SignUpPage()),
            ),
            child: const Text('Sign Up'),
          ),
        ],
      );
    }

    return PopupMenuButton<String>(
      icon: CircleAvatar(
        radius: 16,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: Text(
          _username![0].toUpperCase(),
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold),
        ),
      ),
      onSelected: (value) {
        if (value == 'logout') _logout();
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Logged in as', style: TextStyle(fontSize: 10)),
              Text(_username!, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 20),
              SizedBox(width: 8),
              Text('Logout'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent(int totalPages) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'text',
                label: Text('Texts'),
                icon: Icon(Icons.description_outlined),
              ),
              ButtonSegment(
                value: 'video',
                label: Text('Videos'),
                icon: Icon(Icons.videocam_outlined),
              ),
            ],
            selected: {_currentContentType},
            onSelectionChanged: (Set<String> newSelection) {
              _selectContentType(newSelection.first);
            },
          ),
        ),
        Expanded(
          child: _contentItems.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  itemCount: _contentItems.length,
                  itemBuilder: (context, index) {
                    final item = _contentItems[index];
                    return _currentContentType == 'video'
                        ? VideoContentCard(item: item)
                        : TextContentCard(item: item);
                  },
                ),
        ),
        if (totalPages > 1) _buildPaginationBar(totalPages),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text(
            'No content found.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationBar(int totalPages) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: _currentPage > 1 ? () => _fetchPageData(_currentPage - 1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Page $_currentPage of $totalPages',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            onPressed: _currentPage < totalPages ? () => _fetchPageData(_currentPage + 1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget? _buildFAB() {
    if (_username == null) return null;
    return FloatingActionButton.extended(
      onPressed: () async {
        final page = _currentContentType == 'video' ? const UploadVideoPage() : const UploadTextPage();
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
        if (result == true) {
          _fetchInitialData();
        }
      },
      icon: const Icon(Icons.add),
      label: Text('Add ${_currentContentType == 'text' ? 'Text' : 'Video'}'),
    );
  }
}
