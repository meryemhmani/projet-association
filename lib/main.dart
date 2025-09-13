import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:radioweb/services/AuthService.dart';
import 'package:provider/provider.dart';
import 'Api/Api.dart';
import 'auth/login.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
    Provider<AuthService>(

    create: (_) => AuthService(AppConfig.secureStorage),
    ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mon App Accessible',
      theme: ThemeData(
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16, height: 1.5),
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const AccessibleLoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
