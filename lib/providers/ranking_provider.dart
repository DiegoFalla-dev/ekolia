import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firestore_service.dart';
import 'firestore_service_provider.dart';
import 'auth_provider.dart';

class RankingEntry {
  final String uid;
  final String displayName;
  final String email;
  final int points;
  final int ranking;

  const RankingEntry({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.points,
    required this.ranking,
  });
}

class RankingState {
  final List<RankingEntry> entries;
  final bool isLoading;
  final int? currentUserRanking;

  const RankingState({
    this.entries = const [],
    this.isLoading = false,
    this.currentUserRanking,
  });
}

class RankingNotifier extends StateNotifier<RankingState> {
  final FirestoreService _firestore;
  final Ref _ref;

  RankingNotifier(this._firestore, this._ref) : super(const RankingState(isLoading: true)) {
    _init();
  }

  Future<void> _init() async {
    await _loadData();
  }

  Future<void> _loadData() async {
    state = const RankingState(isLoading: true);
    
    final currentUser = _ref.read(authProvider).user;
    
    // Static entries
    final staticEntries = [
      const RankingEntry(uid: '1', displayName: 'María González', email: 'maria@example.com', points: 2850, ranking: 1),
      const RankingEntry(uid: '2', displayName: 'Carlos Rodríguez', email: 'carlos@example.com', points: 2720, ranking: 2),
      const RankingEntry(uid: '3', displayName: 'Ana Martínez', email: 'ana@example.com', points: 2590, ranking: 3),
      const RankingEntry(uid: '4', displayName: 'Luis Fernández', email: 'luis@example.com', points: 2430, ranking: 4),
      const RankingEntry(uid: '5', displayName: 'Sofia López', email: 'sofia@example.com', points: 2280, ranking: 5),
      const RankingEntry(uid: '6', displayName: 'Diego Sánchez', email: 'diego@example.com', points: 2150, ranking: 6),
      const RankingEntry(uid: '7', displayName: 'Laura Ramírez', email: 'laura@example.com', points: 1980, ranking: 7),
      const RankingEntry(uid: '8', displayName: 'Javier Torres', email: 'javier@example.com', points: 1850, ranking: 8),
      const RankingEntry(uid: '9', displayName: 'Carmen Flores', email: 'carmen@example.com', points: 1720, ranking: 9),
      const RankingEntry(uid: '10', displayName: 'Miguel Ruiz', email: 'miguel@example.com', points: 1590, ranking: 10),
      const RankingEntry(uid: '11', displayName: 'Isabel Moreno', email: 'isabel@example.com', points: 1450, ranking: 11),
      const RankingEntry(uid: '12', displayName: 'Pablo Jiménez', email: 'pablo@example.com', points: 1320, ranking: 12),
      const RankingEntry(uid: '13', displayName: 'Elena Navarro', email: 'elena@example.com', points: 1180, ranking: 13),
      const RankingEntry(uid: '14', displayName: 'Roberto Díaz', email: 'roberto@example.com', points: 1050, ranking: 14),
      const RankingEntry(uid: '15', displayName: 'Patricia Castro', email: 'patricia@example.com', points: 920, ranking: 15),
    ];
    
    List<RankingEntry> finalEntries = List.from(staticEntries);
    int? currentUserRank;
    
    // If user is authenticated, try to get their points from Firestore
    if (currentUser != null && currentUser.id.isNotEmpty) {
      try {
        final userDoc = await _firestore.getUserProfile(currentUser.id);
        if (userDoc.exists) {
          final userData = userDoc.data();
          final userPoints = (userData?['points'] as int?) ?? 0;
          final userName = currentUser.displayName();
          final userEmail = currentUser.email;
          
          // Remove user if already in static list
          finalEntries.removeWhere((e) => e.uid == currentUser.id);
          
          // Find ranking position based on points
          int position = finalEntries.where((e) => e.points > userPoints).length + 1;
          
          // Create user entry
          final userEntry = RankingEntry(
            uid: currentUser.id,
            displayName: userName,
            email: userEmail,
            points: userPoints,
            ranking: position,
          );
          
          // Insert user in correct position
          if (position <= finalEntries.length) {
            finalEntries.insert(position - 1, userEntry);
          } else {
            finalEntries.add(userEntry);
          }
          
          // Update rankings for all entries after insertion
          for (int i = 0; i < finalEntries.length; i++) {
            finalEntries[i] = RankingEntry(
              uid: finalEntries[i].uid,
              displayName: finalEntries[i].displayName,
              email: finalEntries[i].email,
              points: finalEntries[i].points,
              ranking: i + 1,
            );
          }
          
          currentUserRank = position;
        }
      } catch (e) {
        // ignore: avoid_print
        print('Error loading user profile for ranking: $e');
      }
    }
    
    state = RankingState(
      entries: finalEntries,
      isLoading: false,
      currentUserRanking: currentUserRank,
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> refresh() async {
    await _loadData();
  }
}

final rankingProvider = StateNotifierProvider<RankingNotifier, RankingState>((ref) {
  final firestore = ref.watch(firestoreServiceProvider);
  return RankingNotifier(firestore, ref);
});
