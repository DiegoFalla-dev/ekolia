import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ekolia/services/firebase_auth_service.dart';

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService();
});
