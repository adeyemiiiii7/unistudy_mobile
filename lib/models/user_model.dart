// lib/models/user_model.dart
class UserModel {
  final String id;
  final String name;
  final String email;
  final String userType; // 'student' or 'leader'
  final List<String> groupIds; // Groups this user is part of
  final List<String> leadingGroupIds; // Groups this user leads (empty for students)

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.userType,
    this.groupIds = const [],
    this.leadingGroupIds = const [],
  });

  bool get isGroupLeader => userType == 'leader';
}