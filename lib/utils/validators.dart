import 'package:flutter/widgets.dart';
import 'package:ekolia/l10n/app_localizations.dart';

class Validators {
  static final RegExp _emailRegExp = RegExp(
    r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}",
  );

  /// Valida si el email tiene formato correcto.
  /// Devuelve un mensaje localizado usando `AppLocalizations`, o null si válido.
  static String? validateEmail(BuildContext context, String? value) {
    final l = AppLocalizations.of(context);
    if (value == null || value.trim().isEmpty) return l?.required ?? 'Required';
    if (!_emailRegExp.hasMatch(value.trim())) return l?.invalidEmail ?? 'Invalid email';
    return null;
  }

  /// Valida si la contraseña cumple la longitud mínima.
  static String? validatePassword(BuildContext context, String? value, {int minLength = 6}) {
    final l = AppLocalizations.of(context);
    if (value == null || value.isEmpty) return l?.required ?? 'Required';
    if (value.length < minLength) return l != null ? l.minPassword(minLength) : 'Minimum $minLength characters';
    return null;
  }

  /// Valida que las dos contraseñas coincidan.
  static String? validateConfirmPassword(BuildContext context, String? value, String? original,
      {int minLength = 6}) {
    final base = validatePassword(context, value, minLength: minLength);
    if (base != null) return base;
    final l = AppLocalizations.of(context);
    if (value != original) return l?.passwordsDoNotMatch ?? 'Passwords do not match';
    return null;
  }
}


