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

  /// Guarda una actividad del usuario en Firestore
  Future<String> saveActivity(String uid, Map<String, dynamic> activityData) async {
    final data = Map<String, dynamic>.from(activityData);
    // Persist a concrete timestamp to avoid nulls when ordering
    try {
      final parsed = data['createdAt'];
      if (parsed is String) {
        data['createdAt'] = DateTime.parse(parsed);
      } else if (parsed is! DateTime) {
        data['createdAt'] = DateTime.now();
      }
    } catch (_) {
      data['createdAt'] = DateTime.now();
    }
    
    try {
      final doc = await _db.collection('users').doc(uid).collection('activities').add(data);
      print('Activity saved to Firestore with ID: ${doc.id}');
      return doc.id;
    } on FirebaseException catch (e) {
      print('Error saving activity: code=${e.code} message=${e.message}');
      rethrow;
    } catch (e) {
      print('Error saving activity: $e');
      rethrow;
    }
  }

  /// Obtiene todas las actividades del usuario
  Future<List<Map<String, dynamic>>> getUserActivities(String uid) async {
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('activities')
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  /// Actualiza o crea un reto del usuario con su progreso
  Future<void> saveUserChallenge(String uid, String challengeId, Map<String, dynamic> progressData) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('challenges')
        .doc(challengeId)
        .set(progressData, SetOptions(merge: true));
  }

  /// Obtiene todos los retos del usuario
  Future<Map<String, Map<String, dynamic>>> getUserChallenges(String uid) async {
    final snapshot = await _db.collection('users').doc(uid).collection('challenges').get();
    final map = <String, Map<String, dynamic>>{};
    for (final doc in snapshot.docs) {
      map[doc.id] = doc.data();
    }
    return map;
  }

  /// Actualiza el ranking del usuario en su perfil
  Future<void> updateUserRanking(String uid, int ranking) async {
    await _db.collection('users').doc(uid).update({
      'ranking': ranking,
      'lastRankingUpdate': FieldValue.serverTimestamp(),
    });
  }

  /// Obtiene todos los usuarios ordenados por puntos para calcular ranking
  Future<List<Map<String, dynamic>>> getAllUsersForRanking() async {
    final snapshot = await _db
        .collection('users')
        .orderBy('points', descending: true)
        .get();
    return snapshot.docs.map((doc) => {'uid': doc.id, ...doc.data()}).toList();
  }
}
