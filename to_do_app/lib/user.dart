import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 6)
class User {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String username;

  @HiveField(3)
  final String hashedPassword;

  @HiveField(4)
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.hashedPassword,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'hashedPassword': hashedPassword,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      hashedPassword: json['hashedPassword'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
