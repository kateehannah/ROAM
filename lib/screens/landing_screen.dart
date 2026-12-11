
import 'dart:async';
import 'package:flutter/material.dart';
import 'welcome_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const WelcomeScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final screenWidth = MediaQuery.sizeOf(context).width;
    final logoWidth = (screenWidth * 0.68).clamp(180.0, 300.0).toDouble();

=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    return Scaffold(
      backgroundColor: const Color(0xFF4385A0),
      body: SafeArea(
        child: Center(
<<<<<<< HEAD
          child: Image.asset(
            'assets/images/roam_logo.png',
            width: logoWidth,
            fit: BoxFit.contain,
=======
          child: FractionalTranslation(
            translation: const Offset(0, -0.16),
            child: Image.asset(
              'assets/images/roam_logo.png',
              width: MediaQuery.sizeOf(context).width * 0.68,
              fit: BoxFit.contain,
            ),
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
          ),
        ),
      ),
    );
  }
}
