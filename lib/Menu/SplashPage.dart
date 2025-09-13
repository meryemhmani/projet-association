import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../auth/login.dart';
import 'Menu.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final storage = FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    final accessToken = await storage.read(key: 'access_token');
    final accountId = await storage.read(key: 'account_id');

    if (accessToken != null && accountId != null) {
      // Token existant → aller directement à MenuPage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MenuPage()),
      );
    } else {
      // Pas de token → aller à LoginPage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AccessibleLoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
