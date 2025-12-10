class Activity {
  final String category;
  final String description;
  final double co2;
  final DateTime createdAt;

  Activity({required this.category, required this.description, required this.co2, DateTime? createdAt}) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'description': description,
      'co2': co2,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      category: json['category'] as String,
      description: json['description'] as String,
      co2: (json['co2'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

