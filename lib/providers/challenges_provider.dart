import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/challenge.dart';
import '../services/local_storage_service.dart';
import '../services/firestore_service.dart';
import 'local_storage_provider.dart';
import 'firestore_service_provider.dart';
import 'auth_provider.dart';

enum ChallengeStatus { available, enrolled, completed }

class ChallengeProgress {
  final Challenge challenge;
  final ChallengeStatus status;
  final bool badgeEarned;
  final DateTime? completedAt;

  const ChallengeProgress({
    required this.challenge,
    this.status = ChallengeStatus.available,
    this.badgeEarned = false,
    this.completedAt,
  });

  ChallengeProgress copyWith({
    ChallengeStatus? status,
    bool? badgeEarned,
    DateTime? completedAt,
  }) {
    return ChallengeProgress(
      challenge: challenge,
      status: status ?? this.status,
      badgeEarned: badgeEarned ?? this.badgeEarned,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'challenge': {
          'id': challenge.id,
          'title': challenge.title,
          'description': challenge.description,
          'frequency': challenge.frequency,
          'tags': challenge.tags,
          'points': challenge.points,
        },
        'status': status.name,
        'badgeEarned': badgeEarned,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory ChallengeProgress.fromJson(Map<String, dynamic> json) {
    final c = json['challenge'] as Map<String, dynamic>;
    return ChallengeProgress(
      challenge: Challenge(
        id: c['id'] as String,
        title: c['title'] as String,
        description: c['description'] as String,
        frequency: c['frequency'] as String,
        tags: (c['tags'] as List?)?.cast<String>() ?? const [],
        points: (c['points'] as num).toInt(),
      ),
      status: ChallengeStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'available'),
        orElse: () => ChallengeStatus.available,
      ),
      badgeEarned: json['badgeEarned'] as bool? ?? false,
      completedAt: json['completedAt'] != null ? DateTime.tryParse(json['completedAt'] as String) : null,
    );
  }
}

class ChallengesState {
  final List<ChallengeProgress> items;
  final bool isLoading;

  const ChallengesState({this.items = const [], this.isLoading = false});

  int get totalPoints => items
      .where((c) => c.status == ChallengeStatus.completed)
      .fold<int>(0, (sum, c) => sum + c.challenge.points);

  List<String> get badges => items
      .where((c) => c.badgeEarned)
      .map((c) => c.challenge.title)
      .toList();

  ChallengeProgress? find(String id) => items.firstWhere(
        (c) => c.challenge.id == id,
        orElse: () => const ChallengeProgress(
          challenge: Challenge(id: '', title: '', description: '', frequency: '', points: 0),
        ),
      );
}

class ChallengesNotifier extends StateNotifier<ChallengesState> {
  final Ref _ref;
  final LocalStorageService _storage;
  final FirestoreService _firestore;
  String? _uid;

  ChallengesNotifier(this._ref, this._storage, this._firestore) : super(const ChallengesState(isLoading: true)) {
    _init();
  }

  Future<void> _init() async {
    _ref.listen(authProvider, (prev, next) {
      final newUid = next.user?.id;
      if (newUid != _uid) {
        _uid = newUid;
        _load();
      }
    });
    _uid = _ref.read(authProvider).user?.id;
    await _load();
  }

  Future<void> _load() async {
    if (_uid == null) {
      state = const ChallengesState(items: [], isLoading: false);
      return;
    }
    state = ChallengesState(items: state.items, isLoading: true);
    
    try {
      // Load from Firestore first
      final firestoreChallenges = await _firestore.getUserChallenges(_uid!);
      if (firestoreChallenges.isNotEmpty) {
        final progresses = firestoreChallenges.entries
            .map((e) => ChallengeProgress.fromJson((e.value as Map).cast<String, dynamic>()))
            .toList();
        state = ChallengesState(items: progresses, isLoading: false);
        
        // Update local cache
        for (final entry in firestoreChallenges.entries) {
          await _storage.saveChallengeEnroll(_uid!, entry.key, entry.value);
        }
        
        // Update user points in Firestore profile
        final totalPoints = progresses
            .where((c) => c.status == ChallengeStatus.completed)
            .fold<int>(0, (sum, c) => sum + c.challenge.points);
        await _firestore.updateUserProfile(_uid!, {'points': totalPoints});
        return;
      }
      
      // Fallback to local storage
      final raw = await _storage.getUserChallenges(_uid!);
      final progresses = raw.entries
          .map((e) => ChallengeProgress.fromJson((e.value as Map).cast<String, dynamic>()))
          .toList();
      state = ChallengesState(items: progresses, isLoading: false);
    } catch (e) {
      // ignore: avoid_print
      print('Error loading challenges: $e');
      state = const ChallengesState(items: [], isLoading: false);
    }
  }

  Future<void> enroll(Challenge challenge) async {
    if (_uid == null) return;
    final existing = state.items.where((c) => c.challenge.id == challenge.id).toList();
    final prog = (existing.isNotEmpty ? existing.first : ChallengeProgress(challenge: challenge))
        .copyWith(status: ChallengeStatus.enrolled);
    await _persist(prog);
  }

  Future<void> complete(String challengeId) async {
    if (_uid == null) return;
    final prog = state.items.firstWhere(
      (c) => c.challenge.id == challengeId,
      orElse: () => throw Exception('challenge not found'),
    );
    final updated = prog.copyWith(
      status: ChallengeStatus.completed,
      badgeEarned: true,
      completedAt: DateTime.now(),
    );
    await _persist(updated);
  }

  Future<void> markCompleted(String challengeId) => complete(challengeId);

  Future<void> _persist(ChallengeProgress progress) async {
    if (_uid == null) return;
    // optimistic update
    final others = state.items.where((c) => c.challenge.id != progress.challenge.id).toList();
    state = ChallengesState(items: [progress, ...others], isLoading: false);
    
    try {
      // Save to Firestore
      await _firestore.saveUserChallenge(_uid!, progress.challenge.id, progress.toJson());
      
      // Save to local storage as cache
      await _storage.saveChallengeEnroll(_uid!, progress.challenge.id, progress.toJson());
      
      // Update user points in Firestore if completed
      if (progress.status == ChallengeStatus.completed) {
        await _firestore.addPointsToUser(_uid!, progress.challenge.points);
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error persisting challenge: $e');
    }
  }
}

final challengesProvider = StateNotifierProvider<ChallengesNotifier, ChallengesState>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  final firestore = ref.watch(firestoreServiceProvider);
  return ChallengesNotifier(ref, storage, firestore);
});
