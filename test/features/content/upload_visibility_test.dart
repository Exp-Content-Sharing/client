import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:client/main.dart';
import 'package:client/core/network/api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../helpers/mock_interceptor.dart';

void main() {
  setUp(() {
    dio.interceptors.clear();
    dio.interceptors.add(getMockInterceptor());
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('Upload FAB is hidden when not logged in', (WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.text('Add Text'), findsNothing);
  });

  testWidgets('Upload FAB is visible when logged in', (WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({'username': 'testuser'});
    
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('Add Text'), findsOneWidget);
  });
}
