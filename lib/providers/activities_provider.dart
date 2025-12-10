import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/activity.dart';
import '../services/local_storage_service.dart';
import '../services/firestore_service.dart';
import 'local_storage_provider.dart';
import 'firestore_service_provider.dart';
import 'auth_provider.dart';

class ActivitiesState {
  final List<Activity> items;
  final bool isLoading;
  
  ActivitiesState(this.items, {this.isLoading = false});

  double get totalCO2 => items.fold(0.0, (d, a) => d + a.co2);
  
  Map<String, double> get categoryCO2 {
    final map = <String, double>{};
    for (final activity in items) {
      map[activity.category] = (map[activity.category] ?? 0.0) + activity.co2;
    }
    return map;
  }
  
  double get monthlyTotal {
    final now = DateTime.now();
    final thisMonth = items.where((a) => 
      a.createdAt.year == now.year && a.createdAt.month == now.month
    );
    return thisMonth.fold(0.0, (sum, a) => sum + a.co2);
  }
  
  double get dailyAverage {
    if (items.isEmpty) return 0.0;
    final oldest = items.map((a) => a.createdAt).reduce((a, b) => a.isBefore(b) ? a : b);
    final days = DateTime.now().difference(oldest).inDays + 1;
    return totalCO2 / days;
  }
}

class ActivitiesNotifier extends StateNotifier<ActivitiesState> {
  final LocalStorageService _storage;
  final FirestoreService _firestore;
  final Ref _ref;
  String? _currentUserId;

  ActivitiesNotifier(this._storage, this._firestore, this._ref): super(ActivitiesState([], isLoading: true)) {
    _init();
  }

  Future<void> _init() async {
    // Listen to auth changes
    _ref.listen(authProvider, (previous, next) {
      final newUserId = next.user?.id;
      if (newUserId != _currentUserId) {
        _currentUserId = newUserId;
        _loadActivities();
      }
    });
    
    // Load initial data
    _currentUserId = _ref.read(authProvider).user?.id;
    await _loadActivities();
  }

  Future<void> _loadActivities() async {
    state = ActivitiesState(state.items, isLoading: true);
    
    try {
      List<Activity> activities;
      
      if (_currentUserId != null) {
        // Load from local storage
        final jsonList = await _storage.getActivities(_currentUserId!);
        activities = jsonList.map((json) => Activity.fromJson(json)).toList();
      } else {
        // Guest user - show static sample data
        activities = _getStaticActivities();
      }
      
      activities.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = ActivitiesState(activities);
    } catch (e) {
      // ignore: avoid_print
      print('Error loading activities: $e');
      // Fallback to static data
      state = ActivitiesState(_getStaticActivities());
    }
  }

  List<Activity> _getStaticActivities() {
    final now = DateTime.now();
    return [
      Activity(
        category: 'Transporte',
        description: 'Viaje en metro',
        co2: 2.5,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      Activity(
        category: 'Alimentación',
        description: 'Comida vegetariana',
        co2: 1.8,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Activity(
        category: 'Energía',
        description: 'Uso de electricidad en casa',
        co2: 5.2,
        createdAt: now.subtract(const Duration(days: 1, hours: 5)),
      ),
      Activity(
        category: 'Transporte',
        description: 'Caminata al trabajo',
        co2: 0.0,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Activity(
        category: 'Alimentación',
        description: 'Compra de productos locales',
        co2: 0.5,
        createdAt: now.subtract(const Duration(days: 2, hours: 8)),
      ),
      Activity(
        category: 'Transporte',
        description: 'Uso de bicicleta',
        co2: 0.0,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      Activity(
        category: 'Energía',
        description: 'Ahorro con paneles solares',
        co2: -3.5,
        createdAt: now.subtract(const Duration(days: 3, hours: 4)),
      ),
      Activity(
        category: 'Alimentación',
        description: 'Comida en restaurante',
        co2: 4.2,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      Activity(
        category: 'Transporte',
        description: 'Viaje en autobús',
        co2: 3.1,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Activity(
        category: 'Energía',
        description: 'Uso eficiente de electrodomésticos',
        co2: 2.0,
        createdAt: now.subtract(const Duration(days: 6)),
      ),
    ];
  }

  Future<void> add(Activity activity) async {
    // Optimistic update - add to UI immediately
    state = ActivitiesState([activity, ...state.items]);
    
    try {
      if (_currentUserId != null) {
        // Save to local storage
        await _storage.saveActivity(_currentUserId!, activity.toJson());
      }
      // Don't try to save to Firestore to avoid permission issues
    } catch (e) {
      // ignore: avoid_print
      print('Error saving activity: $e');
      // Reload from storage to keep state consistent
      await _loadActivities();
    }
  }

  Future<void> clear() async {
    if (_currentUserId == null) return;
    
    state = ActivitiesState([]);
    await _storage.clearUserData(_currentUserId!);
  }
  
  Future<void> refresh() async {
    await _loadActivities();
  }
}

final activitiesProvider = StateNotifierProvider<ActivitiesNotifier, ActivitiesState>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  final firestore = ref.watch(firestoreServiceProvider);
  return ActivitiesNotifier(storage, firestore, ref);
});
