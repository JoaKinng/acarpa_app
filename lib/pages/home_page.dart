import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1E8),
      appBar: AppBar(
        title: const Text('Acarpa'),
        backgroundColor: const Color(0xFF2E4A2F),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Listado de productos Acarpa',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}