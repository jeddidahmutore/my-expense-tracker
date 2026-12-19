import 'package:expense_tracker/screens/login.dart';
import 'package:expense_tracker/theming/theme_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ThemeNotifier switches between light and dark themes', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = ThemeNotifier();
    await Future<void>.delayed(Duration.zero);
    expect(notifier.getTheme()?.brightness, Brightness.light);

    notifier.setDarkMode();
    expect(notifier.getTheme()?.brightness, Brightness.dark);

    notifier.setLightMode();
    expect(notifier.getTheme()?.brightness, Brightness.light);
  });

  test('ThemeNotifier restores a saved dark theme', () async {
    SharedPreferences.setMockInitialValues({'themeMode': 'dark'});
    final notifier = ThemeNotifier();
    await Future<void>.delayed(Duration.zero);
    expect(notifier.getTheme()?.brightness, Brightness.dark);
  });

  testWidgets('Login screen shows the sign in form', (tester) async {
    tester.view.physicalSize = const Size(412 * 2, 915 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Log In'), findsWidgets);
    expect(find.text('Sign Up'), findsOneWidget);
  });
}
