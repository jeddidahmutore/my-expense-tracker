// Importing necessary packages and files.
import 'package:expense_tracker/models/add_expense.dart';
import 'package:expense_tracker/screens/dashboard.dart';
import 'package:expense_tracker/screens/home.dart';
import 'package:expense_tracker/screens/login.dart';
import 'package:expense_tracker/screens/settings.dart';
import 'package:expense_tracker/screens/stats.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Importing the ThemeNotifier class for theme management.
import '../theming/theme_manager.dart';

class Nav extends StatefulWidget {
  Nav({super.key});

  @override
  State<Nav> createState() => _NavState();
}

class _NavState extends State<Nav> {
  // Variable to track the current page index.
  int currentPageIndex = 0;

  // Function to sign out the user.
  Future<Future> _signOut()  async{
    await FirebaseAuth.instance.signOut();
    return Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (BuildContext context) {
          return const LoginScreen();
        }), (r) {
          return false;
        });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeNotifier>(
        builder: (context, theme, child) => Scaffold(
          appBar: AppBar(
            title: const Text('Field Service Management'),
            actions: [
              PopupMenuButton(
                icon: const Icon(Icons.more_vert,),
                itemBuilder: (BuildContext context) => <PopupMenuEntry>[
                  PopupMenuItem(
                    child: ListTile(
                      onTap: () {
                        _signOut(); // Sign out when menu item is selected.
                      },
                      title: const Text('LogOut'),
                    ),
                  ),
                ],
              )
            ],
          ),
          // Bottom Navigation Bar
          bottomNavigationBar: NavigationBar(
            animationDuration: const Duration(milliseconds: 1000),
            destinations: const <Widget>[
              NavigationDestination(
                icon: Icon(Icons.home),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.ac_unit),
                label: 'Service',
              ),
              NavigationDestination(
                icon: Icon(Icons.stacked_bar_chart),
                label: 'Analytics ',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
            onDestinationSelected: (int index) {
              setState(() {
                currentPageIndex = index;
              });
            },
            selectedIndex: currentPageIndex,
          ),
          body: <Widget>[
            const Dashboard(),
            const Home(),   // Display Home screen at index 0.
            const AnalyticsScreen(), // Display ChartApp screen at index 1.
            const SettingsScreen(), // Display Settings screen at index 2.
          ][currentPageIndex],
          floatingActionButton: FloatingActionButton(
            onPressed: (){
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => AddExpense(),
                  fullscreenDialog: true,
                ),
              );
            },
            tooltip: 'Add Service Request',
            child: const Icon(Icons.add),
          ),
        )
    );
  }
}
