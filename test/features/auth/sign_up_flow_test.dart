import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:client/features/auth/presentation/pages/sign_up_page.dart';
import 'package:client/features/auth/presentation/pages/sign_in_page.dart';
import 'package:client/core/network/api_client.dart';
import '../../helpers/mock_interceptor.dart';

void main() {
  setUp(() {
    dio.interceptors.clear();
    dio.interceptors.add(getMockInterceptor());
  });

  testWidgets('Successful Sign Up Flow', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignUpPage()));

    // Fill the form
    await tester.enterText(find.widgetWithText(TextFormField, 'Username'), 'testuser');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'test@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'password123');

    // Tap Sign Up
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump(); // Start request

    // Verify loading indicator
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle(); // Finish request and navigation

    // Verify Snackbar
    expect(find.text('Registration successful! Please sign in.'), findsOneWidget);

    // Verify navigation to Sign In page
    expect(find.byType(SignInPage), findsOneWidget);
  });

  testWidgets('Sign Up Validation - Empty Fields', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignUpPage()));

    // Tap Sign Up without filling anything
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    // Verify validation messages
    expect(find.text('Please enter your username'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
