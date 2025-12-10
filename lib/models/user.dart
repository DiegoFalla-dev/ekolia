class User {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String country;
  final DateTime? birthDate;
  final String? gender;
  final bool isGuest;

  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.country,
    this.birthDate,
    this.gender,
    this.isGuest = false,
  });

  /// Returns full name (firstName + lastName) or email as fallback
  String displayName() {
    if (isGuest) return firstName;
    final full = '${firstName.trim()} ${lastName.trim()}'.trim();
    return full.isNotEmpty ? full : email;
  }

  factory User.guest(String name) => User(
        id: 'guest',
        firstName: name,
        lastName: '',
        email: '',
        country: '',
        birthDate: null,
        gender: null,
        isGuest: true,
      );
}
