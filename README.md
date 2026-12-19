# Field Service Management App

[![CI](https://github.com/jephtahmutore/my-expense-tracker/actions/workflows/ci.yml/badge.svg)](https://github.com/jephtahmutore/my-expense-tracker/actions/workflows/ci.yml)

A Flutter and Firebase mobile app for running field service jobs. Staff log service requests for clients (electrical, plumbing, IT support), assign each request to a technician, message the client by SMS as the job moves along, update the job status and see charts of completed work and response times.

The repository is named `my-expense-tracker` because it started as an expense tracker. The app has since become a field service management tool, and the Firestore collection that stores service requests is still called `expense` from that first version.

## Screenshots

The screenshots below are taken automatically by CI from the web build on every push to `main`. Only the screens that work without a signed in account can be captured this way; the screens behind the login need a Firebase account and live data.

| Login | Sign up |
| :---: | :---: |
| <img src="docs/screenshots/01_login.png" width="260" alt="Login screen"> | <img src="docs/screenshots/02_sign_up.png" width="260" alt="Sign up screen"> |

## Features

| Area | What it does | Where in the code |
| --- | --- | --- |
| Accounts | Email and password sign up and login with Firebase Authentication. New users get a profile in the `users` collection. | `lib/screens/login.dart`, `lib/screens/sign_up.dart` |
| Navigation | Bottom navigation with Dashboard, Service, Analytics and Settings, plus log out. | `lib/screens/nav.dart` |
| Service requests | List of all requests with client name, category, time, date and status. Requests can be deleted after a confirmation prompt. | `lib/screens/home.dart` |
| New and edit request | Form for category (Electrical, Plumbing, IT Support), client name, client number, time, description and date, with the device GPS location and an optional photo uploaded to Firebase Storage. | `lib/models/add_expense.dart`, `lib/models/edit_expense.dart` |
| Request details | Share the request details, assign it to a technician from the users list, update the status (In Progress or Completed) and send the client an SMS such as "On my way" or "Service completed". | `lib/screens/expense_view.dart` |
| Technician dashboard | Shows the requests assigned to the signed in technician from the `assignments` collection, filtered by status. | `lib/screens/dashboard.dart` |
| Analytics | Syncfusion charts for requests completed over time, average response time and the mix of service types requested. | `lib/screens/stats.dart` |
| Settings | Light and dark theme saved on the device, a notifications toggle, language and default category selectors, and a Roles and Permissions dialog that sets a user's role (Technician, Manager or Admin) in Firestore. | `lib/screens/settings.dart`, `lib/theming/theme_manager.dart` |

Notes on the current state of the code:

* The SMS feature uses the `telephony` plugin, which only works on Android.
* The notifications toggle and the language and default category selectors change the screen but are not saved yet. The theme choice is saved.

## Tech stack

* Flutter and Dart
* Firebase Authentication, Cloud Firestore, Firebase Storage and Firebase Analytics
* Provider for theme state, SharedPreferences for saving the theme
* Syncfusion Flutter Charts
* Geolocator, Image Picker, Share Plus, Telephony and Fluttertoast

## How to run

1. Install Flutter (stable channel).
2. Clone the repository and fetch packages:

   ```bash
   git clone https://github.com/jephtahmutore/my-expense-tracker.git
   cd my-expense-tracker
   flutter pub get
   ```

3. Run it on an Android device or emulator, or in Chrome:

   ```bash
   flutter run
   flutter run -d chrome
   ```

The app is wired to the Firebase project in `lib/firebase_options.dart` and `android/app/google-services.json`. To use your own backend, create a Firebase project, enable Email and Password sign in, Firestore and Storage, and run `flutterfire configure` to regenerate those files.

If Firebase cannot be initialised on a platform (for example Windows or Linux, which have no options in `firebase_options.dart`), the app still starts and shows the login screen instead of crashing.

To run the checks that CI runs:

```bash
flutter analyze
flutter test
flutter build web --release
```

## Project structure

```
lib/
  main.dart                 App entry point, Firebase setup, theme provider, login or home routing
  firebase_options.dart     Firebase configuration per platform
  models/
    add_expense.dart        New service request form
    edit_expense.dart       Edit service request form
  screens/
    login.dart              Login screen
    sign_up.dart            Sign up screen
    nav.dart                Bottom navigation shell
    home.dart               Service request list
    dashboard.dart          Technician dashboard
    expense_view.dart       Request details, assignment, SMS and status updates
    stats.dart              Analytics charts
    settings.dart           Theme, preferences, roles and permissions
  services/
    storage_manager.dart    SharedPreferences helper
  theming/
    theme_manager.dart      Light and dark theme notifier
test/
  widget_test.dart          Theme and login screen tests
tool/
  screenshots.mjs           Playwright script used by CI to capture screenshots
```

## Continuous integration

`.github/workflows/ci.yml` runs on every push and pull request: `flutter analyze`, `flutter test`, a release web build, and Playwright screenshots of the web build. On pushes to `main` the refreshed screenshots are committed back to `docs/screenshots`.

## Author

Jeddidah Mutore Jephtah, software engineer, Zimbabwe. [github.com/jephtahmutore](https://github.com/jephtahmutore)

## License

MIT. See [LICENSE](LICENSE).
