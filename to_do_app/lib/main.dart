import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import 'hive_init.dart';
import 'auth_provider.dart';
import 'auth_service.dart';
import 'auth_wrapper.dart';
import 'user.dart'; // Ensure this file defines the User class

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveInit.init();

  final userBox = Hive.box<User>('users');
  final authService = AuthService(userBox);

  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthProvider(authService)..initialize(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Enhanced To-Do List',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}
