import 'package:flutter/material.dart';
import 'package:newiteam/helpers/colors.dart';
import 'package:newiteam/home/home.dart';
import 'package:newiteam/start/login.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  runApp(const Main());
}

class Main extends StatelessWidget {
  const Main({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iTeam',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryGreen),
      ),
      home: const AuthChecker(),
    );
  }
}

class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  bool _isLoading = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'auth_token');
    final expiryStr = await storage.read(key: 'auth_token_expiry');

    if (token != null && expiryStr != null) {
      final expiry = DateTime.tryParse(expiryStr);
      if (expiry != null && expiry.isAfter(DateTime.now())) {
        setState(() {
          _loggedIn = true;
        });
      } else {
        await storage.delete(key: 'auth_token');
        await storage.delete(key: 'auth_token_expiry');
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return _loggedIn ? const Home() : const Login();
  }
}
