import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AcarpaApp());
}

class AcarpaApp extends StatelessWidget {
  const AcarpaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Acarpa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E4A2F),
        ),
        useMaterial3: true,
      ),
      home: const HomeTestPage(),
    );
  }
}

class HomeTestPage extends StatelessWidget {
  const HomeTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF5F1E8),
      body: Center(
        child: Text(
          'Acarpa conectado a Firebase',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2E4A2F),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}