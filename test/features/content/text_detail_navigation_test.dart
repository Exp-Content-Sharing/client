import 'package:flutter_test/flutter_test.dart';
import 'package:client/main.dart';
import 'package:client/features/content/presentation/pages/text_content_detail_page.dart';
import 'package:client/core/network/api_client.dart';
import '../../helpers/mock_interceptor.dart';

void main() {
  setUp(() {
    dio.interceptors.clear();
    dio.interceptors.add(getMockInterceptor());
  });

  testWidgets('Text content list and detail navigation', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify it loads the list.
    // By default it shows "Video 1", "Video 2" etc from mock_data/content_list.json
    expect(find.text('Video 1'), findsOneWidget);
    expect(find.text('Description 1'), findsOneWidget);
    
    // Tap on the first item.
    await tester.tap(find.text('Video 1'));
    await tester.pumpAndSettle();

    // Verify navigation to Detail Page.
    expect(find.byType(TextContentDetailPage), findsOneWidget);
    expect(find.text('Video 1'), findsOneWidget); // Title in AppBar
    expect(find.text('Description 1'), findsOneWidget);
    expect(find.text('Text 1'), findsOneWidget); // Full text content
  });
}
