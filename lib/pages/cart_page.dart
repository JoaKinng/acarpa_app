import 'package:flutter/material.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1E8),
      appBar: AppBar(
        title: const Text('Carrito de compras'),
        backgroundColor: const Color(0xFF2E4A2F),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Carrito de compras',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}