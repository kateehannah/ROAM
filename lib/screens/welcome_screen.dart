
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
<<<<<<< HEAD
import 'admin_sign_in_screen.dart';
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
import 'sign_in_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const primaryColor = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const borderColor = Color(0xFF4385A0);

  Widget _roleCard({
    required String title,
    required String description,
<<<<<<< HEAD
    String? imagePath,
    IconData? icon,
=======
    required String imagePath,
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(
          color: borderColor,
          width: 1.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          child: Row(
            children: [
<<<<<<< HEAD
              if (imagePath != null)
                Image.asset(
                  imagePath,
                  width: 52,
                  height: 58,
                  fit: BoxFit.contain,
                )
              else
                SizedBox(
                  width: 52,
                  height: 58,
                  child: Icon(icon, size: 40, color: borderColor),
                ),
=======
              Image.asset(
                imagePath,
                width: 52,
                height: 58,
                fit: BoxFit.contain,
              ),
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: darkBlue,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      description,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: const Color(0xFF777777),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              const Icon(
                Icons.arrow_forward,
                color: borderColor,
                size: 25,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectRole(BuildContext context, String role) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => SignInScreen(
        role: role,
      ),
    ),
  );
}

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ROAM LOGO HEADER
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  10, 8, 10, 0,
                ),
                child: Image.asset(
                  'assets/images/roam_logo_blue.png',
                  width: 100,
                  height: 40,
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.contain,
                ),
              ),

              // MAIN CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    23, 32, 23, 30,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 420,
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          // WELCOME HEADING
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Welcome',
                              style: GoogleFonts.poppins(
                                fontSize: 68,
                                fontWeight: FontWeight.w800,
                                color: primaryColor,
                                height: 1,
                              ),
                            ),
                          ),

                          Text(
                            'ROAM',
                            style: GoogleFonts.poppins(
                              fontSize: 76,
                              fontWeight: FontWeight.w800,
                              color: darkBlue,
                              height: 1,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(
                            'Choose how you will use ROAM.',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: darkBlue,
                            ),
                          ),

                          const SizedBox(height: 18),

                          // STUDENT CARD
                          _roleCard(
                            title: 'Student',
                            description:
                                'View schedules, exams and the floor map. '
                                'Report concerns in Help.',
                            imagePath:
                                'assets/images/student_icon.png',
                            onTap: () {
                              _selectRole(context, 'Student');
                            },
                          ),

                          const SizedBox(height: 18),

                          // FACULTY CARD
                          _roleCard(
                            title: 'Prof / Faculty',
                            description:
                                'Class and exam schedules, proctoring, '
                                'and room booking.',
                            imagePath:
                                'assets/images/faculty_icon.png',
                            onTap: () {
                              _selectRole(
                                context,
                                'Prof / Faculty',
                              );
                            },
                          ),
<<<<<<< HEAD

                          const SizedBox(height: 18),

                          // ADMIN CARD
                          _roleCard(
                            title: 'Admin',
                            description:
                                'Approve room requests, manage exams '
                                'and view reports.',
                            icon: Icons.admin_panel_settings_outlined,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AdminSignInScreen(),
                                ),
                              );
                            },
                          ),
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
