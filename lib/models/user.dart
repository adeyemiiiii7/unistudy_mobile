class User {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String major;
  final int currentYear;
  final String role;
  final bool isActive;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.major,
    required this.currentYear,
    required this.role,
    required this.isActive,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      major: json['major'] ?? '',
      currentYear: json['currentYear'] ?? 1,
      role: json['role'] ?? 'student',
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'major': major,
      'currentYear': currentYear,
      'role': role,
      'isActive': isActive,
    };
  }

  User copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? major,
    int? currentYear,
    String? role,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      major: major ?? this.major,
      currentYear: currentYear ?? this.currentYear,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }
} 