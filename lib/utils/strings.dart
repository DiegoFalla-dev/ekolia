import 'package:flutter/material.dart';

class S {
  final Locale locale;
  S(this.locale);

  static S of(BuildContext context) => S(Localizations.localeOf(context));

  bool get es => locale.languageCode == 'es';

  String get appTitle => 'Ekolia';
  String get welcomeSubtitle => es
      ? 'Seguimiento de tu huella de carbono personal'
      : 'Track your personal carbon footprint';
  String get signIn => es ? 'Iniciar sesión' : 'Sign in';
  String get register => es ? 'Registrarse' : 'Register';
  String get continueGuest => es ? 'Continuar como invitado' : 'Continue as guest';
  String get guest => es ? 'Invitado' : 'Guest';
  String get dashboard => es ? 'Dashboard' : 'Dashboard';
  String get challenges => es ? 'Retos' : 'Challenges';
  String get achievements => es ? 'Logros' : 'Achievements';
  String get ranking => es ? 'Ranking' : 'Ranking';
  String get settings => es ? 'Ajustes' : 'Settings';
  String get theme => es ? 'Tema' : 'Theme';
  String get language => es ? 'Idioma' : 'Language';
}
