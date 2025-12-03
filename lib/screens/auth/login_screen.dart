import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validators.dart';
import 'package:ekolia/l10n/app_localizations.dart';
import '../../utils/error_messages.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: Localizations.localeOf(context).languageCode == 'es' ? 'Correo' : 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => Validators.validateEmail(context, v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: Localizations.localeOf(context).languageCode == 'es' ? 'Contraseña' : 'Password'),
                obscureText: true,
                validator: (v) => Validators.validatePassword(context, v, minLength: 6),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          setState(() => _isLoading = true);
                          final success = await ref
                              .read(authProvider.notifier)
                              .loginWithEmail(
                                email: _emailController.text.trim(),
                                password: _passwordController.text,
                              );
                          if (!mounted) return;
                          final current = ref.read(authProvider);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!mounted) return;
                            if (success) {
                              Navigator.pop(context);
                            } else {
                              final msg = localizedAuthError(context, current.errorCode);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                            }
                          });
                          setState(() => _isLoading = false);
                        },
                  child: _isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(AppLocalizations.of(context)?.signIn ?? (Localizations.localeOf(context).languageCode == 'es' ? 'Entrar' : 'Sign in')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
