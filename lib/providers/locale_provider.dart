import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/local_preferences_service.dart';

class LocaleNotifier extends StateNotifier<Locale?> {
	final LocalPreferencesService _prefs;
	LocaleNotifier(this._prefs) : super(null) {
		_load();
	}

	Future<void> _load() async {
		final code = await _prefs.getLocaleCode();
		if (code == null) {
			state = null; // follow system
		} else {
			state = Locale(code);
		}
	}

	Future<void> setLocale(Locale? locale) async {
		state = locale;
		await _prefs.saveLocaleCode(locale?.languageCode);
	}
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale?>((ref) {
	return LocaleNotifier(LocalPreferencesService());
});
