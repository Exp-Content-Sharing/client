import 'package:flutter_test/flutter_test.dart';
import 'package:client/main.dart';
import 'package:client/features/auth/presentation/pages/sign_in_page.dart';
import 'package:client/features/auth/presentation/pages/sign_up_page.dart';
import 'package:client/core/network/api_client.dart';
import '../../helpers/mock_interceptor.dart';

void main() {
  setUp(() {
    dio.interceptors.clear();
    dio.interceptors.add(getMockInterceptor());
  });

  testWidgets('Navigation to Sign In and Sign Up pages', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify "Sign In" button is present.
    expect(find.text('Sign In'), findsOneWidget);
    
    // Tap "Sign In" and verify navigation.
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    // Go back.
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Verify "Sign Up" button is present.
    expect(find.text('Sign Up'), findsOneWidget);

    // Tap "Sign Up" and verify navigation.
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.byType(SignUpPage), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
