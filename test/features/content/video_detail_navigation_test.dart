import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:client/main.dart';
import 'package:client/features/content/presentation/pages/video_content_detail_page.dart';
import 'package:client/core/network/api_client.dart';
import '../../helpers/mock_interceptor.dart';

void main() {
  MediaKit.ensureInitialized();
  setUp(() {
    dio.interceptors.clear();
    dio.interceptors.add(getMockInterceptor());
  });

  testWidgets('Video content list and detail navigation', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Switch to Videos segment
    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();

    // Verify it loads the list.
    expect(find.text('Video 1'), findsOneWidget);
    
    // Tap on the first item.
    await tester.tap(find.text('Video 1'));
    await tester.pumpAndSettle();

    // Verify navigation to Video Detail Page.
    expect(find.byType(VideoContentDetailPage), findsOneWidget);
    expect(find.text('Video 1'), findsOneWidget); // Title in AppBar
    expect(find.text('Description 1'), findsOneWidget);
    // Since we didn't add videoUrl to fixtures yet, it might show "No video URL found."
    // But it should at least navigate to the page.
  });
}
