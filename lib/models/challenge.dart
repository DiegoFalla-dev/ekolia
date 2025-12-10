class Challenge {
  final String id;
  final String title;
  final String description;
  final String frequency;
  final List<String> tags;
  final int points;

  const Challenge({required this.id, required this.title, required this.description, required this.frequency, this.tags = const [], required this.points});
}
