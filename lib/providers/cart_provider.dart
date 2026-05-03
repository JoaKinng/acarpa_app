import 'package:flutter/material.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items {
    return _items;
  }

  int get totalItems {
    int total = 0;

    for (final CartItem item in _items) {
      total += item.quantity;
    }

    return total;
  }

  double get totalPrice {
    double total = 0;

    for (final CartItem item in _items) {
      total += item.subtotal;
    }

    return total;
  }

  bool get isEmpty {
    return _items.isEmpty;
  }

  void addProduct(Product product) {
    final int index = _items.indexWhere(
      (CartItem item) => item.product.id == product.id,
    );

    if (index >= 0) {
      if (_items[index].quantity < product.stock) {
        _items[index].quantity++;
      }
    } else {
      if (product.stock > 0) {
        _items.add(
          CartItem(
            product: product,
            quantity: 1,
          ),
        );
      }
    }

    notifyListeners();
  }

  void removeProduct(String productId) {
    _items.removeWhere(
      (CartItem item) => item.product.id == productId,
    );

    notifyListeners();
  }

  void removeProductsByIds(List<String> productIds) {
    _items.removeWhere(
      (CartItem item) => productIds.contains(item.product.id),
    );

    notifyListeners();
  }

  void increaseQuantity(String productId) {
    final int index = _items.indexWhere(
      (CartItem item) => item.product.id == productId,
    );

    if (index >= 0) {
      final CartItem item = _items[index];

      if (item.quantity < item.product.stock) {
        item.quantity++;
        notifyListeners();
      }
    }
  }

  void decreaseQuantity(String productId) {
    final int index = _items.indexWhere(
      (CartItem item) => item.product.id == productId,
    );

    if (index >= 0) {
      final CartItem item = _items[index];

      if (item.quantity > 1) {
        item.quantity--;
      } else {
        _items.removeAt(index);
      }

      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}