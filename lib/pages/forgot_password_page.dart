import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1E8),
      appBar: AppBar(
        title: const Text('Recuperar contraseña'),
        backgroundColor: const Color(0xFF2E4A2F),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Pantalla para recuperar contraseña',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}