// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:client/core/network/api_client.dart';

import 'package:client/main.dart';
import 'helpers/mock_interceptor.dart';

void main() {
  setUp(() {
    dio.interceptors.clear();
    dio.interceptors.add(getMockInterceptor());
  });

  testWidgets('Content Browser smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title is present.
    expect(find.text('Content Browser'), findsOneWidget);

    // Initially it should show a loading indicator.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Wait for the mock data to load.
    await tester.pumpAndSettle();

    // Verify the mock data is rendered.
    expect(find.text('Video 1'), findsOneWidget);
    expect(find.text('Video 3'), findsOneWidget);
    expect(find.text('Description 1'), findsOneWidget);
    expect(find.text('Video 2'), findsOneWidget);
  });
}
