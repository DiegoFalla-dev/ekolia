import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../models/user.dart';
import '../services/local_preferences_service.dart';
import 'firebase_auth_service_provider.dart';
import 'firestore_service_provider.dart';
import '../services/firestore_service.dart';
import '../services/firebase_auth_service.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final String? errorCode;

  const AuthState({this.user, this.isLoading = false, this.errorCode});

  bool get isAuthenticated => user != null;
  AuthState copyWith({User? user, bool? isLoading, String? errorCode}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      errorCode: errorCode,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LocalPreferencesService _prefs;
  final FirebaseAuthService _firebaseAuth;
  final FirestoreService _firestore;
  StreamSubscription<fb.User?>? _sub;

  AuthNotifier(this._prefs, this._firebaseAuth, this._firestore) : super(const AuthState()) {
    _restoreGuest();
    _sub = _firebaseAuth.authStateChanges().listen((fbUser) async {
      if (fbUser != null) {
        // Try to load full profile from Firestore
        try {
          final docSnap = await _firestore.getUserProfile(fbUser.uid);
          if (docSnap.exists) {
            final profile = docSnap.data();
            if (profile != null) {
              state = AuthState(user: User(
                id: fbUser.uid,
                firstName: profile['firstName'] as String? ?? '',
                lastName: profile['lastName'] as String? ?? '',
                email: fbUser.email ?? '',
                country: profile['country'] as String? ?? '',
                birthDate: profile['birthDate'] != null ? DateTime.tryParse(profile['birthDate'] as String) : null,
                gender: profile['gender'] as String?,
              ));
              return;
            }
          }
        } catch (e) {
          // ignore: avoid_print
          print('Error loading profile from Firestore: $e');
        }
        state = AuthState(user: _mapFbUser(fbUser));
      } else {
        // if there is a guest stored, keep it; otherwise clear
        // do not immediately clear here to preserve guest sessions
        _restoreGuest();
      }
    });
  }

  User _mapFbUser(fb.User fbUser) {
    return User(
      id: fbUser.uid,
      firstName: fbUser.displayName ?? fbUser.email ?? 'User',
      lastName: '',
      email: fbUser.email ?? '',
      country: '',
    );
  }

  Future<void> _restoreGuest() async {
    final name = await _prefs.getGuestName();
    if (name != null && name.isNotEmpty) {
      state = AuthState(user: User.guest(name));
    }
  }

  Future<bool> loginWithEmail({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, errorCode: null);
    try {
      final cred = await _firebaseAuth.signInWithEmail(email, password);
      final fbUser = cred.user;
      if (fbUser != null) {
        // Try to load full profile from Firestore
        try {
          final docSnap = await _firestore.getUserProfile(fbUser.uid);
          if (docSnap.exists) {
            final profile = docSnap.data();
            if (profile != null) {
              state = AuthState(user: User(
                id: fbUser.uid,
                firstName: profile['firstName'] as String? ?? '',
                lastName: profile['lastName'] as String? ?? '',
                email: fbUser.email ?? '',
                country: profile['country'] as String? ?? '',
                birthDate: profile['birthDate'] != null ? DateTime.tryParse(profile['birthDate'] as String) : null,
                gender: profile['gender'] as String?,
              ));
              return true;
            }
          }
        } catch (e) {
          // ignore: avoid_print
          print('Error loading profile from Firestore: $e');
        }
        state = AuthState(user: _mapFbUser(fbUser));
        return true;
      }
      state = state.copyWith(isLoading: false, errorCode: 'unexpected');
      return false;
    } on fb.FirebaseAuthException catch (e) {
      // Log for debugging: include code and message
      // This will appear in the debug console / browser console when running web-server
      // so the developer can see why FirebaseAuth failed (e.g., configuration-not-found)
      // ignore: avoid_print
      print('FirebaseAuthException during login: code=${e.code}, message=${e.message}');
      state = state.copyWith(isLoading: false, errorCode: e.code);
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('Unexpected exception during login: $e');
      state = state.copyWith(isLoading: false, errorCode: 'unexpected');
      return false;
    }
  }

  Future<bool> registerWithEmail({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? country,
    DateTime? birthDate,
    String? gender,
  }) async {
    state = state.copyWith(isLoading: true, errorCode: null);
    try {
      final cred = await _firebaseAuth.registerWithEmail(email, password);
      final fbUser = cred.user;
      if (fbUser != null) {
        // Create user object with provided data
        final user = User(
          id: fbUser.uid,
          firstName: firstName ?? '',
          lastName: lastName ?? '',
          email: fbUser.email ?? '',
          country: country ?? '',
          birthDate: birthDate,
          gender: gender,
        );
        state = AuthState(user: user);
        
        // persist profile to Firestore
        try {
          final profile = <String, dynamic>{
            'uid': fbUser.uid,
            'email': fbUser.email ?? '',
            'firstName': firstName ?? '',
            'lastName': lastName ?? '',
            'country': country ?? '',
            'gender': gender ?? '',
            'createdAt': DateTime.now().toIso8601String(),
          };
          if (birthDate != null) profile['birthDate'] = birthDate.toIso8601String();
          await _firestore.createUserProfile(fbUser.uid, profile);
        } catch (_) {
          // ignore Firestore errors for now; registration succeeded
        }
        return true;
      }
      state = state.copyWith(isLoading: false, errorCode: 'unexpected');
      return false;
    } on fb.FirebaseAuthException catch (e) {
      // Log details for debugging registration failures
      // ignore: avoid_print
      print('FirebaseAuthException during register: code=${e.code}, message=${e.message}');
      state = state.copyWith(isLoading: false, errorCode: e.code);
      return false;
    } catch (e) {
      // ignore: avoid_print
      print('Unexpected exception during register: $e');
      state = state.copyWith(isLoading: false, errorCode: 'unexpected');
      return false;
    }
  }

  Future<void> continueAsGuest(String name) async {
    await _prefs.saveGuestName(name);
    state = AuthState(user: User.guest(name));
  }

  // Now the provider exposes error codes; mapping to localized messages
  // is performed by the UI using the locale.

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _prefs.clearGuest();
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final prefs = LocalPreferencesService();
  final firebaseAuth = ref.read(firebaseAuthServiceProvider);
  final firestore = ref.read(firestoreServiceProvider);
  return AuthNotifier(prefs, firebaseAuth, firestore);
});
