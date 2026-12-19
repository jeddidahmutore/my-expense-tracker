import 'package:expense_tracker/firebase_options.dart';
import 'package:expense_tracker/screens/login.dart';
import 'package:expense_tracker/screens/nav.dart';
import 'package:expense_tracker/theming/theme_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


Future<void> main() async {
  // Ensure that the Flutter framework is initialized.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with default options for the current platform.
  // If initialisation fails (for example on a platform with no Firebase
  // options), the app still starts and shows the login screen.
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform
    );
  } catch (e) {
    debugPrint('Firebase initialisation skipped: $e');
  }

  // Run the Flutter application.
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of the application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provide a ChangeNotifier of type ThemeNotifier to the widget tree.
        ChangeNotifierProvider<ThemeNotifier>(
          create: (_) => ThemeNotifier(),
        ),
      ],
      child: Consumer<ThemeNotifier>(
        builder: (context, theme, child) => MaterialApp(
          // Disable the debug banner in the top-right corner.
          debugShowCheckedModeBanner: false,
          // Set the title of the application.
          title: 'Field Service Management',
          // Set the theme based on the ThemeNotifier.
          theme: theme.getTheme(),
          // Set the initial screen to MyHomePage.
          home: const MyHomePage(title: 'Field Service Management'),
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null) {
      // If a user is signed in, navigate to the Nav screen.
      return Nav();
    } else {
      // If no user is signed in, display the LoginScreen.
      return const LoginScreen();
    }
  }
}

