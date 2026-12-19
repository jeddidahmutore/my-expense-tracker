import 'package:expense_tracker/screens/login.dart';
import 'package:expense_tracker/theming/theme_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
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
    // The test font draws every glyph as a full square, so text is wider
    // than on a device. A wider test screen keeps the layout from overflowing.
    tester.view.physicalSize = const Size(600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ChangeNotifierProvider<ThemeNotifier>(
        create: (_) => ThemeNotifier(),
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Log In'), findsWidgets);
    expect(find.text('Sign Up'), findsOneWidget);
  });
}
