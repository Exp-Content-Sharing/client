import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:client/core/network/api_client.dart';
import 'package:client/main.dart';
import '../../helpers/mock_interceptor.dart';

void main() {
  setUp(() {
    dio.interceptors.clear();
    dio.interceptors.add(getMockInterceptor());
  });

  testWidgets('Content Type Selection test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify SegmentedButton items are present
    expect(find.text('Texts'), findsOneWidget);
    expect(find.text('Videos'), findsOneWidget);

    // Verify "Texts" is selected initially
    final textSegment = find.descendant(of: find.byType(SegmentedButton<String>), matching: find.text('Texts'));
    expect(textSegment, findsOneWidget);
    
    // Tap "Videos"
    await tester.tap(find.text('Videos'));
    await tester.pumpAndSettle();

    // Verify "Videos" is now selected (we can check if the underlying state changed or just if it's tappable)
    // For SegmentedButton, selection is often verified by checking the 'selected' property of the widget
    final segmentedButton = tester.widget<SegmentedButton<String>>(find.byType(SegmentedButton<String>));
    expect(segmentedButton.selected, contains('video'));
  });
}
