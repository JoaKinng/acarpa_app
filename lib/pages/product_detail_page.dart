import 'package:flutter/material.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F1E8),
      appBar: AppBar(
        title: const Text('Detalle del producto'),
        backgroundColor: const Color(0xFF2E4A2F),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Detalle de producto',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}