import 'package:flutter/widgets.dart';
import 'package:ekolia/l10n/app_localizations.dart';

String localizedAuthError(BuildContext context, String? code) {
  final l = AppLocalizations.of(context);
  if (code == null) return l?.errorUnexpected ?? 'Unexpected error';
  switch (code) {
    case 'configuration-not-found':
      return l?.errorConfigurationNotFound ??
          'Authentication configuration not found. Check Firebase Console sign-in methods.';
    case 'missing-configuration':
      return l?.errorConfigurationNotFound ??
          'Authentication configuration missing. Check Firebase Console sign-in methods.';
    case 'invalid-email':
      return l?.invalidEmail ?? 'Invalid email';
    case 'user-disabled':
      return l?.errorUserDisabled ?? 'User disabled';
    case 'user-not-found':
      return l?.errorUserNotFound ?? 'User not found';
    case 'wrong-password':
      return l?.errorWrongPassword ?? 'Wrong password';
    case 'too-many-requests':
      return l?.errorTooManyRequests ?? 'Too many attempts, try later';
    case 'email-already-in-use':
      return l?.errorEmailAlreadyInUse ?? 'Email already in use';
    case 'operation-not-allowed':
      return l?.errorOperationNotAllowed ?? 'Operation not allowed';
    case 'weak-password':
      return l?.errorWeakPassword ?? 'Weak password';
    case 'unexpected':
      return l?.errorUnexpected ?? 'Unexpected error';
    default:
      return code;
  }
}
