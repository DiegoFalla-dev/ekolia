import 'package:flutter_riverpod/flutter_riverpod.dart';

class Activity {
  final String category;
  final String description;
  final double co2;
  final DateTime createdAt;

  Activity({required this.category, required this.description, required this.co2, DateTime? createdAt}) : createdAt = createdAt ?? DateTime.now();
}

class ActivitiesState {
  final List<Activity> items;
  ActivitiesState(this.items);

  double get totalCO2 => items.fold(0.0, (d, a) => d + a.co2);
}

class ActivitiesNotifier extends StateNotifier<ActivitiesState> {
  ActivitiesNotifier(): super(ActivitiesState([]));

  void add(Activity a){
    state = ActivitiesState([ ...state.items, a ]);
  }

  void clear(){
    state = ActivitiesState([]);
  }
}

final activitiesProvider = StateNotifierProvider<ActivitiesNotifier, ActivitiesState>((ref) => ActivitiesNotifier());
