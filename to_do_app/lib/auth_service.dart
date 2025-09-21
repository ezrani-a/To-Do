import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'user.dart';

class AuthService {
  final Box<User> _userBox;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  AuthService(this._userBox);

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<String?> registerUser(
    String email,
    String username,
    String password,
  ) async {
    // Check if email already exists
    final existingUser = _userBox.values.firstWhere(
      (user) => user.email == email,
      orElse:
          () => User(
            id: '',
            email: '',
            username: '',
            hashedPassword: '',
            createdAt: DateTime.now(),
          ),
    );

    if (existingUser.id.isNotEmpty) {
      return 'Email already registered';
    }

    // Check if username already exists
    final existingUsername = _userBox.values.firstWhere(
      (user) => user.username == username,
      orElse:
          () => User(
            id: '',
            email: '',
            username: '',
            hashedPassword: '',
            createdAt: DateTime.now(),
          ),
    );

    if (existingUsername.id.isNotEmpty) {
      return 'Username already taken';
    }

    // Create new user
    final newUser = User(
      id:
          DateTime.now().millisecondsSinceEpoch.toString() +
          Random().nextInt(1000).toString(),
      email: email,
      username: username,
      hashedPassword: _hashPassword(password),
      createdAt: DateTime.now(),
    );

    await _userBox.put(newUser.id, newUser);
    await _secureStorage.write(key: 'currentUserId', value: newUser.id);

    return null; // No error
  }

  Future<String?> loginUser(String identifier, String password) async {
    // Try to find user by email or username
    final user = _userBox.values.firstWhere(
      (user) => user.email == identifier || user.username == identifier,
      orElse:
          () => User(
            id: '',
            email: '',
            username: '',
            hashedPassword: '',
            createdAt: DateTime.now(),
          ),
    );

    if (user.id.isEmpty) {
      return 'User not found';
    }

    if (user.hashedPassword != _hashPassword(password)) {
      return 'Invalid password';
    }

    await _secureStorage.write(key: 'currentUserId', value: user.id);
    return null; // No error
  }

  Future<String?> getCurrentUserId() async {
    return await _secureStorage.read(key: 'currentUserId');
  }

  Future<void> logout() async {
    await _secureStorage.delete(key: 'currentUserId');
  }

  Future<User?> getCurrentUser() async {
    final userId = await getCurrentUserId();
    if (userId == null) return null;
    return _userBox.get(userId);
  }

  Future<bool> isLoggedIn() async {
    return await getCurrentUserId() != null;
  }
}
