
import 'package:flutter/material.dart';
import 'screens/landing_screen.dart';
import 'screens/admin_sign_in_screen.dart';

void main() {
  runApp(const RoamApp());
}

class RoamApp extends StatelessWidget {
  const RoamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ROAM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2B6D86),
        ),
      ),
      home: const RoamEntryPoint(),
    );
  }
}

class RoamEntryPoint extends StatelessWidget {
  const RoamEntryPoint({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1024) {
          return const AdminSignInScreen();
        }

        return const LandingScreen();
      },
    );
  }
}
