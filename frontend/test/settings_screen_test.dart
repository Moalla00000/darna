import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:darna/core/theme.dart';
import 'package:darna/features/settings/settings_screen.dart';
import 'package:darna/services/session_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SessionAuthService sessionAuth;

  setUp(() {
    SharedPreferences.setMockInitialValues({'isDarkMode': false});
    sessionAuth = SessionAuthService();
    sessionAuth.resetSession();
  });

  testWidgets('displays Session Locked when unauthenticated',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SettingsScreen(prefsFuture: SharedPreferences.getInstance()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Security'), findsOneWidget);
    expect(find.text('Session Locked'), findsOneWidget);
    expect(find.text('PIN will be required on next unlock'), findsOneWidget);
  });

  testWidgets('tapping Lock Session locks an authenticated session',
      (WidgetTester tester) async {
    sessionAuth.markAuthenticated();
    expect(sessionAuth.isAuthenticated, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SettingsScreen(prefsFuture: SharedPreferences.getInstance()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lock Session'), findsOneWidget);
    await tester.tap(find.text('Lock Session'));
    await tester.pumpAndSettle();

    expect(sessionAuth.isAuthenticated, isFalse);
    expect(find.text('Session Locked'), findsOneWidget);
    expect(
      find.text('Session locked. PIN required on next unlock.'),
      findsOneWidget,
    );
  });
}
