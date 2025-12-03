// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ekolia';

  @override
  String get welcomeSubtitle => 'Track your personal carbon footprint';

  @override
  String get signIn => 'Sign in';

  @override
  String get register => 'Register';

  @override
  String get continueGuest => 'Continue as guest';

  @override
  String get settings => 'Settings';

  @override
  String get required => 'Required';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String minPassword(Object min) {
    return 'Minimum $min characters';
  }

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get passwordLabel => 'Password';

  @override
  String get enter => 'Enter';

  @override
  String get errorUserDisabled => 'User disabled';

  @override
  String get errorUserNotFound => 'User not found';

  @override
  String get errorWrongPassword => 'Wrong password';

  @override
  String get errorTooManyRequests => 'Too many attempts, try later';

  @override
  String get errorEmailAlreadyInUse => 'Email already in use';

  @override
  String get errorOperationNotAllowed => 'Operation not allowed';

  @override
  String get errorWeakPassword => 'Weak password';

  @override
  String get errorUnexpected => 'Unexpected error';

  @override
  String get errorConfigurationNotFound => 'Authentication configuration not found. Check sign-in methods in Firebase Console.';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get spanish => 'Spanish';

  @override
  String get english => 'English';

  @override
  String get guest => 'Guest';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get challenges => 'Challenges';

  @override
  String get achievements => 'Achievements';

  @override
  String get ranking => 'Ranking';

  @override
  String helloUser(Object name) {
    return 'Hello $name!';
  }
}
