import 'package:flutter/material.dart';

import 'pages/cart_page.dart';
import 'pages/forgot_password_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/product_detail_page.dart';
import 'pages/register_page.dart';

class AppRoutes {
  static const String initialRoute = 'login';

  static Map<String, Widget Function(BuildContext)> routes = {
    'login': (BuildContext context) => const LoginPage(),
    'register': (BuildContext context) => const RegisterPage(),
    'home': (BuildContext context) => const HomePage(),
    'productDetail': (BuildContext context) => const ProductDetailPage(),
    'cart': (BuildContext context) => const CartPage(),
    'forgotPassword': (BuildContext context) => const ForgotPasswordPage(),
  };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (BuildContext context) => const LoginPage(),
    );
  }
}