import 'package:flutter/material.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1E8),
      appBar: AppBar(
        title: const Text('Acarpa - Login'),
        backgroundColor: const Color(0xFF2E4A2F),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Pantalla de inicio de sesión',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}