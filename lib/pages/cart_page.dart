import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_item_model.dart';
import '../providers/cart_provider.dart';
import '../services/purchase_service.dart';
import '../theme/app_colors.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final PurchaseService purchaseService = PurchaseService();

  bool isBuying = false;

  String formatPrice(double price) {
    final int value = price.round();
    final String text = value.toString();

    final StringBuffer buffer = StringBuffer();
    int counter = 0;

    for (int i = text.length - 1; i >= 0; i--) {
      buffer.write(text[i]);
      counter++;

      if (counter == 3 && i != 0) {
        buffer.write('.');
        counter = 0;
      }
    }

    return buffer.toString().split('').reversed.join();
  }

  Future<void> buyProducts(CartProvider cartProvider) async {
  if (cartProvider.isEmpty) {
    return;
  }

  setState(() {
    isBuying = true;
  });

  try {
    final List<CartItem> itemsToBuy = List<CartItem>.from(cartProvider.items);

    final List<String> productsWithoutStock =
        await purchaseService.validateStock(itemsToBuy);

    if (productsWithoutStock.isNotEmpty) {
      cartProvider.removeProductsByIds(productsWithoutStock);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.error,
          content: Text(
            'Algunos productos ya no tienen stock suficiente y fueron quitados del carrito.',
          ),
        ),
      );

      return;
    }

    await purchaseService.createPurchase(itemsToBuy);

    cartProvider.clearCart();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.success,
        content: Text(
          'Compra realizada correctamente. Te enviaremos el detalle por correo.',
        ),
      ),
    );

    Navigator.pop(context);
  } on Exception catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.error,
        content: Text(getPurchaseErrorMessage(error.toString())),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        isBuying = false;
      });
    }
  }
}

  String getPurchaseErrorMessage(String error) {
    if (error.contains('user-not-logged-in')) {
      return 'Debes iniciar sesión para comprar.';
    }

    if (error.contains('product-not-found')) {
      return 'Uno de los productos ya no se encuentra disponible.';
    }

    if (error.contains('not-enough-stock')) {
      return 'No hay stock suficiente para completar la compra.';
    }

    if (error.contains('permission-denied')) {
      return 'No tienes permisos para registrar la compra.';
    }

    if (error.contains('network-request-failed')) {
      return 'No hay conexión a internet.';
    }

    return 'No se pudo completar la compra. Intenta nuevamente.';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  decoration: const BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: isBuying
                                ? null
                                : () {
                                    Navigator.pop(context);
                                  },
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                            icon: const Icon(
                              Icons.arrow_back,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Carrito',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          if (!cartProvider.isEmpty)
                            TextButton(
                              onPressed: isBuying
                                  ? null
                                  : () {
                                      cartProvider.clearCart();
                                    },
                              child: const Text(
                                'Vaciar',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cartProvider.isEmpty
                            ? 'Aún no has agregado productos.'
                            : '${cartProvider.totalItems} producto(s) en tu carrito.',
                        style: const TextStyle(
                          color: AppColors.coffee,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: cartProvider.isEmpty
                      ? const EmptyCartView()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                          itemCount: cartProvider.items.length,
                          itemBuilder: (context, index) {
                            final CartItem item = cartProvider.items[index];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: SizedBox(
                                      width: 86,
                                      height: 86,
                                      child: Image.network(
                                        item.product.imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Container(
                                            color: AppColors.cream,
                                            child: const Icon(
                                              Icons.image_not_supported_outlined,
                                              color: AppColors.coffee,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.product.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          item.product.category,
                                          style: const TextStyle(
                                            color: AppColors.coffee,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '\$${formatPrice(item.product.price)} c/u',
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            QuantityButton(
                                              icon: Icons.remove,
                                              onTap: isBuying
                                                  ? () {}
                                                  : () {
                                                      cartProvider
                                                          .decreaseQuantity(
                                                        item.product.id,
                                                      );
                                                    },
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                              ),
                                              child: Text(
                                                item.quantity.toString(),
                                                style: const TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            QuantityButton(
                                              icon: Icons.add,
                                              onTap: isBuying
                                                  ? () {}
                                                  : () {
                                                      cartProvider
                                                          .increaseQuantity(
                                                        item.product.id,
                                                      );
                                                    },
                                            ),
                                            const Spacer(),
                                            IconButton(
                                              onPressed: isBuying
                                                  ? null
                                                  : () {
                                                      cartProvider
                                                          .removeProduct(
                                                        item.product.id,
                                                      );
                                                    },
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Subtotal: \$${formatPrice(item.subtotal)}',
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                if (!cartProvider.isEmpty)
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      border: Border(
                        top: BorderSide(
                          color: AppColors.border,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '\$${formatPrice(cartProvider.totalPrice)}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isBuying
                                ? null
                                : () {
                                    buyProducts(cartProvider);
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.white,
                              disabledBackgroundColor:
                                  AppColors.coffee.withValues(alpha: 0.35),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: isBuying
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.white,
                                    ),
                                  )
                                : const Text(
                                    'Comprar',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class EmptyCartView extends StatelessWidget {
  const EmptyCartView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              color: AppColors.primary,
              size: 62,
            ),
            SizedBox(height: 16),
            Text(
              'Tu carrito está vacío',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Agrega productos desde el catálogo para preparar tu próxima salida.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.coffee,
                fontSize: 14,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const QuantityButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: AppColors.primary,
          size: 18,
        ),
      ),
    );
  }
}