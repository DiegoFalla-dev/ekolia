import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ekolia/l10n/app_localizations.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';
import 'auth/guest_screen.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(AppLocalizations.of(context)?.appTitle ?? 'Ekolia', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 12),
              Text(AppLocalizations.of(context)?.welcomeSubtitle ?? 'Seguimiento de tu huella de carbono personal', style: Theme.of(context).textTheme.bodyLarge),
              const Spacer(),
              ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                child: Text(AppLocalizations.of(context)?.signIn ?? 'Iniciar sesión'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                ),
                child: Text(AppLocalizations.of(context)?.register ?? 'Registrarse'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GuestScreen()),
                ),
                child: Text(AppLocalizations.of(context)?.continueGuest ?? 'Continuar como invitado'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
