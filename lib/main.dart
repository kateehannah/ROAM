
import 'package:flutter/material.dart';
import 'models/user_profile.dart';
import 'screens/admin_home_screen.dart';
import 'screens/admin_profile_screen.dart';
<<<<<<< HEAD
=======
import 'screens/admin_sign_in_screen.dart';
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
import 'screens/faculty_home_screen.dart';
import 'screens/home_screen.dart';
import 'screens/landing_screen.dart';
import 'services/auth_service.dart';
import 'services/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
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

class RoamEntryPoint extends StatefulWidget {
  const RoamEntryPoint({super.key});

  @override
  State<RoamEntryPoint> createState() => _RoamEntryPointState();
}

class _RoamEntryPointState extends State<RoamEntryPoint> {
  Future<UserProfile?>? _profileFuture;

  @override
  void initState() {
    super.initState();
    if (SupabaseConfig.isInitialized &&
        AuthService.instance.currentUser != null) {
      _profileFuture = AuthService.instance.getCurrentProfile();
    }
  }

  Widget _unauthenticatedHome() {
<<<<<<< HEAD
    return const LandingScreen();
=======
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1024) {
          return const AdminSignInScreen();
        }

        return const LandingScreen();
      },
    );
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  }

  @override
  Widget build(BuildContext context) {
    final future = _profileFuture;
    if (future == null) {
      return _unauthenticatedHome();
    }

    return FutureBuilder<UserProfile?>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF4385A0),
            body: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }

        final profile = snapshot.data;
        if (snapshot.hasError || profile == null) {
          return _unauthenticatedHome();
        }

        switch (profile.role) {
          case 'admin':
            AdminAccount.syncFromProfile(profile);
            return const AdminHomeScreen();
          case 'faculty':
            return const FacultyHomeScreen();
          default:
            return const HomeScreen();
        }
      },
    );
  }
}
