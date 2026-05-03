import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../theme/app_colors.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProductService productService = ProductService();
  final AuthService authService = AuthService();

  String searchText = '';
  String selectedCategory = 'Todas';

  final List<String> categories = const [
    'Todas',
    'Cocinillas',
    'Mobiliario',
    'Carpas',
    'Carpas de techo',
    'Estaciones de energía',
    'Iluminación',
    'Accesorios',
  ];

  List<Product> filterProducts(List<Product> products) {
    return products.where((product) {
      final bool matchesSearch =
          product.name.toLowerCase().contains(searchText.toLowerCase()) ||
              product.description
                  .toLowerCase()
                  .contains(searchText.toLowerCase());

      final bool matchesCategory =
          selectedCategory == 'Todas' || product.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  Future<void> logout() async {
    await authService.logout();

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, 'login');
  }

  void addToCart(Product product) {
    context.read<CartProvider>().addProduct(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.success,
        content: Text('${product.name} agregado al carrito.'),
      ),
    );
  }

  void goToProductDetail(Product product) {
    Navigator.pushNamed(
      context,
      'productDetail',
      arguments: product,
    );
  }

  void goToCart() {
    Navigator.pushNamed(context, 'cart');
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
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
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
                          const Expanded(
                            child: Text(
                              'Acarpa',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: goToCart,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.shopping_bag_outlined,
                                    color: AppColors.primary,
                                    size: 22,
                                  ),
                                  if (cartProvider.totalItems > 0) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      cartProvider.totalItems.toString(),
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: logout,
                            icon: const Icon(
                              Icons.logout,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Productos para camping, ruta y overlanding.',
                        style: TextStyle(
                          color: AppColors.coffee,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        onChanged: (value) {
                          setState(() {
                            searchText = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Buscar cocinillas, carpas, energía...',
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.coffee,
                          ),
                          filled: true,
                          fillColor: AppColors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 58,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(width: 10);
                    },
                    itemBuilder: (context, index) {
                      final String category = categories[index];
                      final bool isSelected = category == selectedCategory;

                      return ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (_) {
                          setState(() {
                            selectedCategory = category;
                          });
                        },
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.white,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? AppColors.white
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide(
                          color:
                              isSelected ? AppColors.primary : AppColors.border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: StreamBuilder<List<Product>>(
                    stream: productService.getProducts(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Error al cargar productos:\n${snapshot.error}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.error,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }

                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        );
                      }

                      final List<Product> products = snapshot.data ?? [];
                      final List<Product> filteredProducts =
                          filterProducts(products);

                      if (products.isEmpty) {
                        return const Center(
                          child: Text(
                            'Aún no hay productos disponibles.',
                            style: TextStyle(
                              color: AppColors.coffee,
                              fontSize: 16,
                            ),
                          ),
                        );
                      }

                      if (filteredProducts.isEmpty) {
                        return const Center(
                          child: Text(
                            'No encontramos productos con esos filtros.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.coffee,
                              fontSize: 16,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final Product product = filteredProducts[index];

                          return ProductCard(
                            product: product,
                            onTap: () {
                              goToProductDetail(product);
                            },
                            onAddToCart: () {
                              addToCart(product);
                            },
                          );
                        },
                      );
                    },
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