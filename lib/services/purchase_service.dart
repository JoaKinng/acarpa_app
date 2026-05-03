import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/cart_item_model.dart';

class PurchaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  Future<List<String>> validateStock(List<CartItem> items) async {
    final List<String> productsWithoutStock = [];

    for (final CartItem item in items) {
      final DocumentSnapshot<Map<String, dynamic>> productDoc =
          await _firestore.collection('products').doc(item.product.id).get();

      if (!productDoc.exists) {
        productsWithoutStock.add(item.product.id);
        continue;
      }

      final Map<String, dynamic>? data = productDoc.data();
      final num currentStock = data?['stock'] ?? 0;

      if (currentStock.toInt() < item.quantity) {
        productsWithoutStock.add(item.product.id);
      }
    }

    return productsWithoutStock;
  }

  Future<void> createPurchase(List<CartItem> items) async {
    final User? currentUser = _firebaseAuth.currentUser;

    if (currentUser == null) {
      throw Exception('user-not-logged-in');
    }

    double total = 0;

    final WriteBatch batch = _firestore.batch();

    for (final CartItem item in items) {
      final DocumentReference<Map<String, dynamic>> productRef =
          _firestore.collection('products').doc(item.product.id);

      final DocumentSnapshot<Map<String, dynamic>> productSnapshot =
          await productRef.get();

      if (!productSnapshot.exists) {
        throw Exception('product-not-found');
      }

      final Map<String, dynamic>? data = productSnapshot.data();
      final num currentStock = data?['stock'] ?? 0;

      if (currentStock.toInt() < item.quantity) {
        throw Exception('not-enough-stock');
      }

      total += item.subtotal;

      batch.update(productRef, {
        'stock': currentStock.toInt() - item.quantity,
      });
    }

    final DocumentReference<Map<String, dynamic>> purchaseRef =
        _firestore.collection('purchases').doc();

    batch.set(purchaseRef, {
      'userId': currentUser.uid,
      'userEmail': currentUser.email,
      'total': total,
      'status': 'completed',
      'createdAt': FieldValue.serverTimestamp(),
      'message': 'Correo de confirmación simulado para evaluación.',
      'items': items.map((item) {
        return {
          'productId': item.product.id,
          'name': item.product.name,
          'category': item.product.category,
          'price': item.product.price,
          'quantity': item.quantity,
          'subtotal': item.subtotal,
        };
      }).toList(),
    });

    await batch.commit();
  }
}