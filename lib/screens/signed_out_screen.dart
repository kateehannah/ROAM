import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'sign_in_screen.dart';

class SignedOutScreen extends StatelessWidget {
  final String role;

const SignedOutScreen({
  super.key,
  this.role = 'Student',
});

  static const Color primary = Color(0xFF2B6D86);
  static const Color darkBlue = Color(0xFF17485F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8F5FA),
              Color(0xFFA5D5E1),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 30,
            ),
            child: Column(
              children: [
                const SizedBox(height: 155),

                // SUCCESS ICON
                Container(
                  width: 150,
                  height: 150,
                  decoration: const BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 105,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 28),

                // SUCCESS TITLE
                Text(
                  'You are\nsigned out',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 50,
                    fontWeight: FontWeight.w800,
                    color: darkBlue,
                    height: 1.05,
                  ),
                ),

                const SizedBox(height: 22),

                // DESCRIPTION
                Text(
                  'See you next time. Sign in again to view '
                  'your schedule and alerts.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: primary,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 40),

                // SIGN IN AGAIN BUTTON
                SizedBox(
                  width: 265,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {
                     Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(
    builder: (context) => SignInScreen(
      role: role,
    ),
  ),
  (route) => false,
);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      'Sign in again',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
