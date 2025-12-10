import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/auth_provider.dart';
import 'package:ekolia/l10n/app_localizations.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);
    final s = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s?.settings ?? 'Settings')),
      body: ListView(
        children: [
          ListTile(
            title: Text(s?.theme ?? 'Theme'),
            subtitle: Text(themeMode == ThemeMode.dark ? (s?.dark ?? 'Dark') : themeMode == ThemeMode.light ? (s?.light ?? 'Light') : (s?.system ?? 'System')),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              onChanged: (m) async {
                final newMode = m ?? ThemeMode.system;
                await ref.read(themeProvider.notifier).setTheme(newMode);
              },
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            title: Text(s?.language ?? 'Language'),
            trailing: DropdownButton<Locale?>(
              value: locale,
              onChanged: (l) async => await ref.read(localeProvider.notifier).setLocale(l),
              items: [
                DropdownMenuItem(value: null, child: Text(s?.system ?? 'System')),
                DropdownMenuItem(value: const Locale('es'), child: Text(s?.spanish ?? 'Spanish')),
                DropdownMenuItem(value: const Locale('en'), child: Text(s?.english ?? 'English')),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Cerrar sesión'),
                  content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancelar'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await ref.read(authProvider.notifier).signOut();
                if (context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
