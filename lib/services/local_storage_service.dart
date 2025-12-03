import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple local storage for activities, challenge enrollments and pending points.
/// Data model is intentionally lightweight: JSON maps keyed by userId.
class LocalStorageService {
  static const _keyActivities = 'ekolia.activities';
  static const _keyChallenges = 'ekolia.challenges';
  static const _keyPendingPoints = 'ekolia.pending_points';

  Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

  Future<void> saveActivity(String userId, Map<String, dynamic> activity) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_keyActivities);
    final data = raw != null ? json.decode(raw) as Map<String, dynamic> : <String, dynamic>{};
    final list = (data[userId] as List?)?.cast<Map<String, dynamic>>() ?? <Map<String, dynamic>>[];
    list.add(activity);
    data[userId] = list;
    await prefs.setString(_keyActivities, json.encode(data));
  }

  Future<List<Map<String, dynamic>>> getActivities(String userId) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_keyActivities);
    if (raw == null) return <Map<String, dynamic>>[];
    final data = json.decode(raw) as Map<String, dynamic>;
    final list = (data[userId] as List?) ?? <dynamic>[];
    return list.map((e) => (e as Map).cast<String, dynamic>()).toList();
  }

  Future<void> saveChallengeEnroll(String userId, String challengeId, Map<String, dynamic> payload) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_keyChallenges);
    final data = raw != null ? json.decode(raw) as Map<String, dynamic> : <String, dynamic>{};
    final userMap = (data[userId] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    userMap[challengeId] = payload;
    data[userId] = userMap;
    await prefs.setString(_keyChallenges, json.encode(data));
  }

  Future<Map<String, dynamic>> getUserChallenges(String userId) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_keyChallenges);
    if (raw == null) return <String, dynamic>{};
    final data = json.decode(raw) as Map<String, dynamic>;
    final userMap = (data[userId] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
    return userMap;
  }

  Future<void> incrementPendingPoints(String userId, int points) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_keyPendingPoints);
    final data = raw != null ? json.decode(raw) as Map<String, dynamic> : <String, dynamic>{};
    final current = (data[userId] as int?) ?? 0;
    data[userId] = current + points;
    await prefs.setString(_keyPendingPoints, json.encode(data));
  }

  Future<int> getPendingPoints(String userId) async {
    final prefs = await _prefs();
    final raw = prefs.getString(_keyPendingPoints);
    if (raw == null) return 0;
    final data = json.decode(raw) as Map<String, dynamic>;
    return (data[userId] as int?) ?? 0;
  }

  /// Clears all locally stored data for the user (after successful sync).
  Future<void> clearUserData(String userId) async {
    final prefs = await _prefs();
    // Clear activities
    final aRaw = prefs.getString(_keyActivities);
    if (aRaw != null) {
      final aData = json.decode(aRaw) as Map<String, dynamic>;
      aData.remove(userId);
      await prefs.setString(_keyActivities, json.encode(aData));
    }
    // Clear challenges
    final cRaw = prefs.getString(_keyChallenges);
    if (cRaw != null) {
      final cData = json.decode(cRaw) as Map<String, dynamic>;
      cData.remove(userId);
      await prefs.setString(_keyChallenges, json.encode(cData));
    }
    // Clear pending points
    final pRaw = prefs.getString(_keyPendingPoints);
    if (pRaw != null) {
      final pData = json.decode(pRaw) as Map<String, dynamic>;
      pData.remove(userId);
      await prefs.setString(_keyPendingPoints, json.encode(pData));
    }
  }
}
