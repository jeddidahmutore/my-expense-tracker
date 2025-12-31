// Importing necessary dependencies and files.
import 'package:expense_tracker/services/storage_manager.dart';
import 'package:flutter/material.dart';

// A class that extends ChangeNotifier to handle theme changes.
class ThemeNotifier with ChangeNotifier {
  // Dark theme properties
  final darkTheme = ThemeData(
    primaryColor: Colors.black,
    brightness: Brightness.dark,
    dividerColor: Colors.black12,
    colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.grey)
        .copyWith(secondary: Colors.white, brightness: Brightness.dark)
        .copyWith(background: const Color(0xFF707070)),
  );

  // Light theme properties
  final lightTheme = ThemeData(
    primaryColor: Colors.white,
    brightness: Brightness.light,
    dividerColor: Colors.white54,
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)
        .copyWith(secondary: const Color(0xFF9F7BFF),
        brightness: Brightness.light)
        .copyWith(background: const Color(0xffe9e9e9)),
  );

  ThemeData? _themeData;

  // Getter to retrieve the current theme.
  ThemeData? getTheme() => _themeData;

  // Constructor to initialize the theme based on saved data.
  ThemeNotifier() {
    StorageManager.readData('themeMode').then((value) {
      var themeMode = value ?? 'light';
      if (themeMode == 'light') {
        _themeData = lightTheme;
      } else {
        _themeData = darkTheme;
      }
      notifyListeners(); // Notify listeners to update UI.
    });
  }

  // Function to set the app to dark mode.
  void setDarkMode() async {
    _themeData = darkTheme;
    StorageManager.saveData('themeMode', 'dark'); // Save dark mode preference.
    notifyListeners(); // Notify listeners to update UI.
  }

  // Function to set the app to light mode.
  void setLightMode() async {
    _themeData = lightTheme;
    StorageManager.saveData('themeMode', 'light'); // Save light mode preference.
    notifyListeners(); // Notify listeners to update UI.
  }
}
