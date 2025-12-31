// Importing the necessary package for handling shared preferences.
import 'package:shared_preferences/shared_preferences.dart';

class StorageManager {
  // Function to save data to local storage based on key and value.
  static void saveData(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();

    // Check the type of value and store it accordingly.
    if (value is int) {
      prefs.setInt(key, value);
    } else if (value is String) {
      prefs.setString(key, value);
    } else if (value is bool) {
      prefs.setBool(key, value);
    } else {
      // Handle other data types if necessary.
    }
  }

  // Function to read data from local storage based on key.
  static Future<dynamic> readData(String key) async {
    final prefs = await SharedPreferences.getInstance();

    // Retrieve the value associated with the given key.
    dynamic obj = prefs.get(key);
    return obj;
  }

  // Function to delete data from local storage based on key.
  static Future<bool> deleteData(String key) async {
    final prefs = await SharedPreferences.getInstance();

    // Remove the value associated with the given key and return a boolean indicating success.
    return prefs.remove(key);
  }
}
