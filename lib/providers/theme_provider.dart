import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/local_preferences_service.dart';

class ThemeNotifier extends StateNotifier<ThemeMode> {
	final LocalPreferencesService _prefs;
	ThemeNotifier(this._prefs) : super(ThemeMode.system) {
		_load();
	}

	Future<void> _load() async {
		final mode = await _prefs.getThemeMode();
		if (mode == 'light') {
		  state = ThemeMode.light;
		} else if (mode == 'dark') {
		  state = ThemeMode.dark;
		} else {
		  state = ThemeMode.system;
		}
	}

	Future<void> setTheme(ThemeMode mode) async {
		state = mode;
		final code = mode == ThemeMode.light ? 'light' : mode == ThemeMode.dark ? 'dark' : 'system';
		await _prefs.saveThemeMode(code);
	}
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
	return ThemeNotifier(LocalPreferencesService());
});
