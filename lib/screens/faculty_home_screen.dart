
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'floor_map_screen.dart';
import 'faculty_schedule_screen.dart';
import 'faculty_examination_screen.dart';
import 'faculty_rooms_screen.dart';
import 'faculty_profile_screen.dart';

class FacultyHomeScreen extends StatefulWidget {
  const FacultyHomeScreen({super.key});

  @override
  State<FacultyHomeScreen> createState() =>
      _FacultyHomeScreenState();
}

class _FacultyHomeScreenState
    extends State<FacultyHomeScreen> {
  static const primaryColor = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const headerColor = Color(0xFF4385A0);

  final ScrollController _classScrollController =
      ScrollController();

  @override
  void dispose() {
    _classScrollController.dispose();
    super.dispose();
  }

  // SAMPLE FACULTY CLASSES
  final List<Map<String, String>> _classes = [
    {
      'subject': 'IT 331 - Application Development',
      'time': '8:00–9:30 AM',
      'room': 'CICS 401',
      'block': 'CS 3103',
    },
    {
      'subject': 'IT 331 - Application Development',
      'time': '9:30–10:00 AM',
      'room': 'CICS 401',
      'block': 'CS 3101',
    },
    {
      'subject': 'IT 321 - Human-computer Interaction',
      'time': '9:30–10:00 AM',
      'room': 'CICS 401',
      'block': 'IT 3201',
    },
  ];

  // TEMPORARY MESSAGE
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryColor,
      ),
    );
  }
void _openSchedule() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          const FacultyScheduleScreen(),
    ),
  );
}

void _openExamination() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          const FacultyExaminationScreen(),
    ),
  );
}

void _openRooms() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          const FacultyRoomsScreen(),
    ),
  );
}
  // OPEN FLOOR MAP
  void _openFloorMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FloorMapScreen(),
      ),
    );
  }

  // SECTION TITLE
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: darkBlue,
      ),
    );
  }

  // CLASS DETAILS POP-UP
  void _showClassDetails(Map<String, String> item) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  item['subject']!,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  "Room: ${item['room']}",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                  ),
                ),

                Text(
                  "Time: ${item['time']}",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                  ),
                ),

                Text(
                  "Block: ${item['block']}",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Close',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // FACULTY CLASS CARD
  Widget _classCard(Map<String, String> item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            _showClassDetails(item);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['subject']!,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: darkBlue,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "${item['time']} · "
                        "${item['room']} · "
                        "${item['block']}",
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                const Icon(
                  Icons.arrow_forward,
                  color: headerColor,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // EXPLORE ROAM CARD
  Widget _exploreCard({
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Material(
      color: primaryColor,
      elevation: 4,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                description,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.white,
                  height: 1.5,
                ),
              ),

              const Spacer(),

              const Align(
                alignment: Alignment.centerRight,
                child: Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // FACULTY HAMBURGER MENU
  Widget _buildMenu() {
    final items = [
      'Home',
      'Class',
      'Floor Map',
      'Examination',
      'Rooms',
      'Profile',
    ];

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.63,
      backgroundColor: headerColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 68,
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.menu,
                    color: Color(0xFFA5D5E1),
                    size: 30,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 4,
                ),
                child: Material(
                  color: item == 'Home'
                      ? const Color(0xFF8EB9CB)
                      : Colors.transparent,
                  borderRadius:
                      BorderRadius.circular(30),
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(30),
                    onTap: () {
                      Navigator.pop(context);

                      if (item == 'Floor Map') {
  _openFloorMap();
} else if (item == 'Class') {
  _openSchedule();
} else if (item == 'Examination') {
  _openExamination();
} else if (item == 'Rooms') {
  _openRooms();
} else if (item == 'Profile') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) =>
          const FacultyProfileScreen(),
    ),
  );
} else if (item != 'Home') {
                        _showMessage('$item selected');
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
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
      endDrawer: _buildMenu(),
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
                  horizontal: 18,
                ),
                decoration: const BoxDecoration(
                  color: headerColor,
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
                            Scaffold.of(drawerContext)
                                .openEndDrawer();
                          },
                          icon: const Icon(
                            Icons.menu,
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
                    horizontal: 20,
                    vertical: 18,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // GREETING
                      Text(
                        'Good day,',
                        style: GoogleFonts.poppins(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: headerColor,
                          height: 1.1,
                        ),
                      ),

                      Text(
                        'Mr. Manalo!',
                        style: GoogleFonts.poppins(
                          fontSize: 50,
                          fontWeight: FontWeight.w800,
                          color: darkBlue,
                          height: 1.1,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // FACULTY ROLE LABEL
                      Container(
                        width: 100,
                        height: 25,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius:
                              BorderRadius.circular(30),
                        ),
                        child: Text(
                          'Faculty',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // NEXT CLASSES
                      _sectionTitle('YOUR NEXT CLASSES'),

                      const SizedBox(height: 8),

                      Container(
                        height: 275,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius:
                              BorderRadius.circular(15),
                          border: Border.all(
                            color: darkBlue,
                            width: 1.5,
                          ),
                        ),
                        child: Scrollbar(
                          controller:
                              _classScrollController,
                          thumbVisibility: true,
                          child: ListView.builder(
                            controller:
                                _classScrollController,
                            padding:
                                const EdgeInsets.only(
                              right: 8,
                            ),
                            itemCount: _classes.length,
                            itemBuilder: (context, index) {
                              return _classCard(
                                _classes[index],
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // EXPLORE ROAM
                      _sectionTitle('EXPLORE ROAM'),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _exploreCard(
                              title: 'Class',
                              description:
                                  'See your courses schedule',
                              onTap: _openSchedule,
                            ),
                          ),

                          const SizedBox(width: 22),

                          Expanded(
                            child: _exploreCard(
                              title: 'Floor Map',
                              description:
                                  'Locate a room by floor',
                              onTap: _openFloorMap,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      Row(
                        children: [
                          Expanded(
                            child: _exploreCard(
                              title: 'Examination',
                              description:
                                  'See your scheduled exams',
                              onTap: _openExamination,
                            ),
                          ),

                          const SizedBox(width: 22),

                          Expanded(
                            child: _exploreCard(
                              title: 'Rooms',
                              description:
                                  'Check and book available rooms',
                              onTap: _openRooms,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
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
