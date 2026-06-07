import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:client/main.dart';
import 'package:client/features/content/presentation/pages/content_page.dart';

import 'package:client/core/network/api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../helpers/mock_interceptor.dart';

void main() {
  setUp(() {
    dio.interceptors.clear();
    dio.interceptors.add(getMockInterceptor());
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('Complete Login Flow and Username Display', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify "Sign In" button is present and click it.
    expect(find.text('Sign In'), findsOneWidget);
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Fill in credentials.
    await tester.enterText(find.widgetWithText(TextFormField, 'Username'), 'testuser');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'password123');

    // Tap Sign In button.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    // Verify redirection to ContentPage and username display.
    expect(find.byType(ContentPage), findsOneWidget);
    
    // Find CircleAvatar with first letter of username (J for john_doe)
    expect(find.byType(CircleAvatar), findsOneWidget);
    expect(find.text('J'), findsOneWidget);

    // Verify Sign In and Sign Up buttons are gone.
    expect(find.text('Sign In'), findsNothing);
    expect(find.text('Sign Up'), findsNothing);

    // Test Logout by opening menu first.
    await tester.tap(find.byType(CircleAvatar));
    await tester.pumpAndSettle();
    
    // Verify username is in the menu
    expect(find.text('john_doe'), findsOneWidget);

    // Tap Logout in menu
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    // Verify Sign In and Sign Up buttons are back.
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.byType(CircleAvatar), findsNothing);
  });
}
