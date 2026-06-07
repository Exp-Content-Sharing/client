import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:client/main.dart';
import 'package:client/features/content/presentation/pages/upload_video_page.dart';
import 'package:client/features/content/presentation/pages/upload_text_page.dart';
import 'package:client/core/network/api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../helpers/mock_interceptor.dart';

void main() {
  setUp(() {
    dio.interceptors.clear();
    dio.interceptors.add(getMockInterceptor());
    FlutterSecureStorage.setMockInitialValues({'username': 'testuser'});
  });

  testWidgets('Navigation to Upload pages based on content type', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Default is text content.
    expect(find.byIcon(Icons.add), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.byType(UploadTextPage), findsOneWidget);
    
    // Go back.
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Switch to video content via SegmentedButton.
    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();

    // Tap FAB again.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.byType(UploadVideoPage), findsOneWidget);
    expect(find.text('Select Video File'), findsOneWidget);
  });
}
