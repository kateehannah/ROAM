import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';
import 'examination_screen.dart';
import 'floor_map_screen.dart';
import 'alerts_screen.dart';
import 'faculty_schedule_screen.dart';
import 'faculty_examination_screen.dart';
import 'faculty_rooms_screen.dart';
import 'faculty_profile_screen.dart';

class LostConnectionScreen extends StatefulWidget {
  final String role;

  const LostConnectionScreen({
    super.key,
    this.role = 'Student',
  });

  @override
  State<LostConnectionScreen> createState() =>
      _LostConnectionScreenState();
}

class _LostConnectionScreenState
    extends State<LostConnectionScreen> {
  static const Color primary = Color(0xFF2B6D86);
  static const Color darkBlue = Color(0xFF17485F);
  static const Color header = Color(0xFF4385A0);

  bool _isRetrying = false;

  // SIMULATED RETRY
  Future<void> _retryConnection() async {
    if (_isRetrying) return;

    setState(() {
      _isRetrying = true;
    });

    await Future.delayed(
      const Duration(seconds: 2),
    );

    if (!mounted) return;

    setState(() {
      _isRetrying = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Still unable to connect. Please try again.',
        ),
        backgroundColor: primary,
      ),
    );
  }

  // GO BACK
  void _goBack() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }
Widget _buildMenu(BuildContext context) {
  final menuItems = [
  'Home',
  'Class',
  'Floor Map',
  'Examination',
  if (widget.role == 'Faculty')
    'Rooms'
  else
    'Alerts',
  'Profile',
];

  return Drawer(
    width: MediaQuery.sizeOf(context).width * 0.63,
    backgroundColor: header,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.zero,
    ),
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CLOSE MENU
          SizedBox(
            height: 68,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.menu_rounded,
                color: Color(0xFFA5D5E1),
                size: 30,
              ),
            ),
          ),

          // MENU OPTIONS
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 28,
              ),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
         onTap: () {
  Navigator.pop(context);

  if (item == 'Home') {
    _goBack();
    return;
  }

  if (item == 'Floor Map') {
    Navigator.push(
      this.context,
      MaterialPageRoute(
        builder: (context) => const FloorMapScreen(),
      ),
    );
    return;
  }

  // FACULTY NAVIGATION
 if (widget.role == 'Faculty') {
  if (item == 'Profile') {
    Navigator.push(
      this.context,
      MaterialPageRoute(
        builder: (context) =>
            const FacultyProfileScreen(),
      ),
    );
    return;
  }
  if (item == 'Rooms') {
    Navigator.push(
      this.context,
      MaterialPageRoute(
        builder: (context) =>
            const FacultyRoomsScreen(),
      ),
    );
    return;
  }
  if (item == 'Class') {
    Navigator.push(
      this.context,
      MaterialPageRoute(
        builder: (context) =>
            const FacultyScheduleScreen(),
      ),
    );
    return;
  }

  if (item == 'Examination') {
    Navigator.push(
      this.context,
      MaterialPageRoute(
        builder: (context) =>
            const FacultyExaminationScreen(),
      ),
    );
    return;
  }
    ScaffoldMessenger.of(this.context).showSnackBar(
      SnackBar(
        content: Text('$item selected'),
        backgroundColor: primary,
      ),
    );
    return;
  }

  // STUDENT NAVIGATION
  if (item == 'Profile') {
    Navigator.pushReplacement(
      this.context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
  } else if (item == 'Class') {
    Navigator.push(
      this.context,
      MaterialPageRoute(
        builder: (context) => const ScheduleScreen(),
      ),
    );
  } else if (item == 'Alerts') {
    Navigator.push(
      this.context,
      MaterialPageRoute(
        builder: (context) => const AlertsScreen(),
      ),
    );
  } else if (item == 'Examination') {
    Navigator.push(
      this.context,
      MaterialPageRoute(
        builder: (context) => const ExaminationScreen(),
      ),
    );
  }
},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 13,
                        ),
                        child: Text(
                          item,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: _buildMenu(context),
drawerScrimColor: Colors.transparent,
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
            children: [
              // HEADER
              Container(
                height: 68,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                decoration: const BoxDecoration(
                  color: header,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(26),
                    bottomRight: Radius.circular(26),
                  ),
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(
                      'assets/images/roam_logo_white_header.png',
                      width: 125,
                      height: 44,
                      fit: BoxFit.contain,
                    ),

                    Builder(
  builder: (drawerContext) {
    return IconButton(
      onPressed: () {
        Scaffold.of(drawerContext).openEndDrawer();
      },
      icon: const Icon(
        Icons.menu_rounded,
        color: Color(0xFFA5D5E1),
        size: 30,
      ),
    );
  },
),
                  ],
                ),
              ),

              // MAIN CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 18,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // TITLE
                      Text(
                        'Lost',
                        style: GoogleFonts.poppins(
                          fontSize: 62,
                          fontWeight: FontWeight.w800,
                          color: primary,
                          height: 1.05,
                        ),
                      ),

                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Connection',
                          style: GoogleFonts.poppins(
                            fontSize: 56,
                            fontWeight: FontWeight.w800,
                            color: darkBlue,
                            height: 1.05,
                          ),
                        ),
                      ),

                      const SizedBox(height: 36),

                      // LOST CONNECTION ICON
                      Center(
  child: Image.asset(
    'assets/images/lost_connection_icon.png',
    width: 154,
    height: 154,
    fit: BoxFit.contain,
  ),
),

                      const SizedBox(height: 28),

                      // ERROR MESSAGE
                      Center(
                        child: Text(
                          'Unable to load data',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: darkBlue,
                          ),
                        ),
                      ),

                      const SizedBox(height: 5),

                      Center(
                        child: Text(
                          'Check your connection and try again.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: darkBlue,
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // RETRY BUTTON
                      Center(
                        child: SizedBox(
                          width: 290,
                          height: 46,
                          child: ElevatedButton(
                            onPressed: _isRetrying
                                ? null
                                : _retryConnection,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: primary,
                              disabledForegroundColor:
                                  Colors.white,
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(30),
                              ),
                            ),
                            child: _isRetrying
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    'Retry',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // GO BACK BUTTON
                      Center(
                        child: SizedBox(
                          width: 290,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: _goBack,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: primary,
                              elevation: 3,
                              side: const BorderSide(
                                color: primary,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              'Go back',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
