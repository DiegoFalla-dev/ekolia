// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Ekolia';

  @override
  String get welcomeSubtitle => 'Seguimiento de tu huella de carbono personal';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get register => 'Registrarse';

  @override
  String get continueGuest => 'Continuar como invitado';

  @override
  String get settings => 'Ajustes';

  @override
  String get required => 'Requerido';

  @override
  String get invalidEmail => 'Correo inválido';

  @override
  String minPassword(Object min) {
    return 'Mínimo $min caracteres';
  }

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get enter => 'Entrar';

  @override
  String get errorUserDisabled => 'Usuario deshabilitado';

  @override
  String get errorUserNotFound => 'Usuario no encontrado';

  @override
  String get errorWrongPassword => 'Contraseña incorrecta';

  @override
  String get errorTooManyRequests => 'Demasiados intentos, inténtalo más tarde';

  @override
  String get errorEmailAlreadyInUse => 'El correo ya está en uso';

  @override
  String get errorOperationNotAllowed => 'Operación no permitida';

  @override
  String get errorWeakPassword => 'Contraseña débil';

  @override
  String get errorUnexpected => 'Error inesperado';

  @override
  String get errorConfigurationNotFound => 'Configuración de autenticación no encontrada. Verifica los métodos de inicio de sesión en la consola de Firebase.';

  @override
  String get theme => 'Tema';

  @override
  String get language => 'Idioma';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Claro';

  @override
  String get dark => 'Oscuro';

  @override
  String get spanish => 'Español';

  @override
  String get english => 'Inglés';

  @override
  String get guest => 'Invitado';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get challenges => 'Retos';

  @override
  String get achievements => 'Logros';

  @override
  String get ranking => 'Ranking';

  @override
  String helloUser(Object name) {
    return '¡Hola $name!';
  }
}
