import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Crea el documento de perfil de usuario bajo `users/{uid}`.
  Future<void> createUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).set(data);
  }

  /// Obtiene el perfil de usuario.
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile(String uid) async {
    return await _db.collection('users').doc(uid).get();
  }

  /// Actualiza campos del perfil de usuario.
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  /// Incrementa puntos del perfil del usuario de forma atómica.
  Future<void> addPointsToUser(String uid, int points) async {
    try {
      final docRef = _db.collection('users').doc(uid);
      // Log for debugging when running locally
      // ignore: avoid_print
      print('FirestoreService.addPointsToUser: uid=$uid points=$points path=${docRef.path}');
      // Use set with merge so the document is created if it doesn't exist,
      // while still applying an atomic increment to the `points` field.
      await docRef.set({'points': FieldValue.increment(points)}, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('FirestoreService.addPointsToUser FAILED: code=${e.code} message=${e.message}');
      rethrow;
    }
  }

  /// Inscribe al usuario en un reto. Crea/actualiza documento en `users/{uid}/challenges/{challengeId}`
  /// y marca `enrolledAt`.
  Future<void> enrollUserInChallenge(String uid, String challengeId, Map<String, dynamic> data) async {
    final doc = _db.collection('users').doc(uid).collection('challenges').doc(challengeId);
    final payload = Map<String, dynamic>.from(data);
    payload['enrolledAt'] = FieldValue.serverTimestamp();
    payload['status'] = 'enrolled';
    try {
      // Debug info about the write path
      // ignore: avoid_print
      print('FirestoreService.enrollUserInChallenge: uid=$uid challengeId=$challengeId path=${doc.path} payloadKeys=${payload.keys.toList()}');
      await doc.set(payload, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // ignore: avoid_print
      print('FirestoreService.enrollUserInChallenge FAILED: code=${e.code} message=${e.message}');
      rethrow;
    }
  }
}
