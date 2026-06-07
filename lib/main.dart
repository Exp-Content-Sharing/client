import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'features/content/presentation/pages/content_page.dart';
import 'core/network/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  try {
    final response = await Dio().get('/config.json');
    if (response.data is Map) {
      AppConfig.baseUrl = response.data['baseUrl'] ?? AppConfig.baseUrl;
    } else if (response.data is String) {
      AppConfig.baseUrl = json.decode(response.data)['baseUrl'] ?? AppConfig.baseUrl;
    }
  } catch (e) {
    // fallback to default
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Content Viewer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ContentPage(),
    );
  }
}
