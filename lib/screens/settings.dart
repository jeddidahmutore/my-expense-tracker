import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theming/theme_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // State variables for various settings.
  String _selectedLanguage = 'English'; // Default language.
  bool _notificationsEnabled = true; // Default notification setting.
  String _defaultServiceCategory = 'General'; // Default service category.
  String? loggedInUserEmail; // To store logged-in user's email

  // Super admin emails
  final List<String> superAdminEmails = ['scenehy@zicta.zm'];

  // List of available languages.
  final List<String> _languages = ['English', 'Spanish', 'French'];

  // List of available service categories.
  final List<String> _serviceCategories = ['General', 'Finance', 'Health', 'IT Support'];
  @override
  void initState() {
    super.initState();
    _getCurrentUser();
  }
  // Get the current logged-in user
  void _getCurrentUser() {
    User? user = FirebaseAuth.instance.currentUser;
    setState(() {
      loggedInUserEmail = user?.email;
    });
  }
  @override
  Widget build(BuildContext context) {
    final ThemeData mode = Theme.of(context);
    final whichMode = mode.brightness;

    return Consumer<ThemeNotifier>(
      builder: (context, theme, child) => Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Section for Theme Preferences.
            const Text(
              'Appearance',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Theme'),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        theme.setLightMode(); // Set theme to light.
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[200],
                      ),
                      child: const Text('Light'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        theme.setDarkMode(); // Set theme to dark.
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[800],
                      ),
                      child: const Text('Dark'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Section for Language Preferences.
            const Text(
              'Language Preferences',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            DropdownButton<String>(
              value: _selectedLanguage,
              items: _languages.map((String language) {
                return DropdownMenuItem<String>(
                  value: language,
                  child: Text(language),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedLanguage = newValue!;
                });
              },
              isExpanded: true,
            ),
            const SizedBox(height: 20),

            // Section for Notification Settings.
            const Text(
              'Notification Settings',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SwitchListTile(
              title: const Text('Enable Notifications'),
              value: _notificationsEnabled,
              onChanged: (bool value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
            ),
            const SizedBox(height: 20),

            // Section for Default Service Category.
            const Text(
              'Default Service Category',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            DropdownButton<String>(
              value: _defaultServiceCategory,
              items: _serviceCategories.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _defaultServiceCategory = newValue!;
                });
              },
              isExpanded: true,
            ),
            const SizedBox(height: 20),

            // Section for User Profile Management.
            const Text(
              'User Management',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            ListTile(
              title: const Text('Manage Profiles'),
              onTap: () {
                // Handle profile management.
              },
              trailing: const Icon(Icons.person),
            ),
            if (superAdminEmails.contains(loggedInUserEmail))
              ListTile(
                title: const Text('Roles & Permissions'),
                onTap: () {
                  _showRolesPermissionsDialog(context);
                },
                trailing: const Icon(Icons.security),
              ),
          ],
        ),
      ),
    );
  }

  // Function to show the Roles & Permissions dialog.
  Future<void> _showRolesPermissionsDialog(BuildContext context) async {
    String? selectedUserEmail;
    String selectedUserId = '';
    String selectedRole = 'Technician';
    String selectedPermission = 'Edit';
    bool isLoading = false; // To manage loader state

    // Fetch user emails and their IDs from Firestore
    List<Map<String, String>> users = [];
    await FirebaseFirestore.instance.collection('users').get().then((snapshot) {
      snapshot.docs.forEach((doc) {
        users.add({
          'id': doc.id,          // Store user ID
          'email': doc.data()['email'] // Store user email
        });
      });
    });

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Roles & Permissions'),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dropdown for selecting user email
                  DropdownButton<String>(
                    hint: const Text('Select User'),
                    value: selectedUserEmail,
                    items: users.map((user) {
                      return DropdownMenuItem<String>(
                        value: user['email'],
                        child: Text(user['email']!),
                        onTap: () {
                          // Save the user ID when an email is selected
                          selectedUserId = user['id']!;
                        },
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        selectedUserEmail = newValue!;
                      });
                    },
                    isExpanded: true,
                  ),
                  const SizedBox(height: 20),

                  // Dropdown for selecting role
                  DropdownButton<String>(
                    value: selectedRole,
                    items: const ['Technician', 'Manager', 'Admin'].map((String role) {
                      return DropdownMenuItem<String>(
                        value: role,
                        child: Text(role),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        selectedRole = newValue!;
                      });
                    },
                    isExpanded: true,
                  ),
                  const SizedBox(height: 20),

                  // Dropdown for selecting permission
                  DropdownButton<String>(
                    value: selectedPermission,
                    items: const ['Edit', 'Update', 'Delete'].map((String permission) {
                      return DropdownMenuItem<String>(
                        value: permission,
                        child: Text(permission),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        selectedPermission = newValue!;
                      });
                    },
                    isExpanded: true,
                  ),
                ],
              );
            },
          ),
          actions: [
            // Submit button with loader
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return ElevatedButton(
                  onPressed: isLoading
                      ? null // Disable button when loading
                      : () async {
                    if (selectedUserId.isNotEmpty) {
                      setState(() {
                        isLoading = true; // Show loader
                      });

                      // Update Firestore with the selected user's ID
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(selectedUserId)
                          .update({
                        'role': selectedRole,
                        'permission': selectedPermission,
                      });

                      setState(() {
                        isLoading = false; // Hide loader after update
                      });

                      Navigator.of(context).pop();

                      // Show success snackbar
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Role and permissions updated successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  child: isLoading
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text('Submit'),
                );
              },
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }



}
