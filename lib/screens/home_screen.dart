
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/class_session.dart';
import '../services/auth_service.dart';
import '../services/room_service.dart';
import '../services/supabase_config.dart';
import 'profile_screen.dart';
import 'package:dotted_border/dotted_border.dart';
import 'schedule_screen.dart';
import 'examination_screen.dart';
<<<<<<< HEAD
=======
import 'faculty_rooms_screen.dart';
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
import 'floor_map_screen.dart';
import 'alerts_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool hasValidBlock;

  const HomeScreen({
    super.key,
    this.hasValidBlock = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late bool _hasValidBlock;
<<<<<<< HEAD
  String _currentBlock = '';
=======
  late String _currentBlock;
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  String _displayName = 'Student';
  List<ClassSession> _classes = [];
  bool _isLoadingClasses = false;

  static const _dayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];

  @override
  void initState() {
    super.initState();

<<<<<<< HEAD
    // The block is assigned by the admin (enrollment roster). No default block.
    final cached = AuthService.instance.cachedProfile;
    _currentBlock = (cached?.block ?? '').trim();
    _hasValidBlock = _currentBlock.isNotEmpty;
    if (cached != null && cached.fullName.trim().isNotEmpty) {
      _displayName = cached.fullName.trim();
    }
=======
    _hasValidBlock = widget.hasValidBlock;
    _currentBlock = _hasValidBlock ? 'CS 3103' : 'CS 3104';
    final cached = AuthService.instance.cachedProfile;
    if (cached != null && cached.fullName.trim().isNotEmpty) {
      _displayName = cached.fullName.trim();
    }
    if (cached?.block != null && cached!.block!.trim().isNotEmpty) {
      _currentBlock = cached.block!.trim();
    }
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    _loadProfileAndClasses();
  }

  Future<void> _loadProfileAndClasses() async {
    if (!SupabaseConfig.isInitialized ||
        AuthService.instance.currentUser == null) {
      return;
    }

    try {
<<<<<<< HEAD
      // Always re-read so a block change made by the admin shows up right away.
      var profile =
          await AuthService.instance.getCurrentProfile(forceRefresh: true);
      if (profile != null && !profile.hasBlock && profile.role == 'student') {
        // Maybe the admin added them to the roster after they signed up.
        profile = await AuthService.instance.syncEnrollment() ?? profile;
      }
      if (!mounted) return;
      final current = profile;
      if (current != null) {
        setState(() {
          if (current.fullName.trim().isNotEmpty) {
            _displayName = current.fullName.trim();
          }
          _currentBlock = (current.block ?? '').trim();
          _hasValidBlock = _currentBlock.isNotEmpty;
          if (!_hasValidBlock) _classes = [];
        });
      }
    } catch (_) {
      // Keep cached display name if profile fetch fails.
=======
      final profile = await AuthService.instance.getCurrentProfile();
      if (!mounted) return;
      if (profile != null) {
        setState(() {
          if (profile.fullName.trim().isNotEmpty) {
            _displayName = profile.fullName.trim();
          }
          if (profile.block != null && profile.block!.trim().isNotEmpty) {
            _currentBlock = profile.block!.trim();
          }
        });
      }
    } catch (_) {
      // Keep cached/default display name if profile fetch fails.
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    }

    await _loadClasses();
  }

  Future<void> _loadClasses() async {
    if (!SupabaseConfig.isInitialized || !_hasValidBlock) return;

    setState(() {
      _isLoadingClasses = true;
    });

    try {
      final rows = await RoomService.instance.getSchedulesForBlock(_currentBlock);
      if (!mounted) return;
      setState(() {
        _classes = rows;
        _isLoadingClasses = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingClasses = false;
      });
    }
  }
  final ScrollController _classScrollController =
      ScrollController();

  @override
  void dispose() {
    _classScrollController.dispose();
    super.dispose();
  }

  static const primaryColor = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const headerColor = Color(0xFF4385A0);

Future<void> _openSchedule() async {
<<<<<<< HEAD
  await Navigator.push(
=======
  final result = await Navigator.push(
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    context,
    MaterialPageRoute(
      builder: (context) => ScheduleScreen(
        hasValidBlock: _hasValidBlock,
<<<<<<< HEAD
        block: _currentBlock.isEmpty ? null : _currentBlock,
=======
        block: _currentBlock,
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      ),
    ),
  );

  if (!mounted) return;
<<<<<<< HEAD
  _loadProfileAndClasses();
=======

  if (result is Map &&
      result['block'] is String &&
      result['hasValidBlock'] is bool) {
    setState(() {
      _currentBlock = result['block'] as String;
      _hasValidBlock = result['hasValidBlock'] as bool;
    });
    _loadClasses();
  }
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
}
  // TEMPORARY NOTIFICATION
  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryColor,
      ),
    );
  }

  // CLASS SCHEDULE CARD
  Widget _classCard({
    required String subject,
    required String schedule,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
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
                        subject,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: darkBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        schedule,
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
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 5),

              Expanded(
                child: Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ),

              const Align(
                alignment: Alignment.bottomRight,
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
void _showClassDetails({
  required String subject,
  required String room,
  required String time,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black54,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subject,
                style: GoogleFonts.poppins(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: darkBlue,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Room $room at $time',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: darkBlue,
                ),
              ),

              const SizedBox(height: 40),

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
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    'Close',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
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
Widget _buildMenu(BuildContext context) {
  final menuItems = [
    'Home',
    'Class',
<<<<<<< HEAD
=======
    'Rooms',
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    'Floor Map',
    'Examination',
    'Alerts',
    'Profile',
  ];

  return Drawer(
    width: MediaQuery.sizeOf(context).width * 0.63,
    backgroundColor: headerColor,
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
                    color: item == 'Home'
                        ? const Color(0xFF8CB8C9)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () async {
  Navigator.pop(context);

  if (item == 'Profile') {
    await Navigator.push(
      this.context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );
    if (!mounted) return;
    _loadProfileAndClasses();
  } else if (item == 'Class') {
  _openSchedule();
<<<<<<< HEAD
=======
} else if (item == 'Rooms') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) => const FacultyRoomsScreen(),
    ),
  );
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
} else if (item == 'Floor Map') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) => const FloorMapScreen(),
    ),
  );
} else if (item == 'Examination') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) => const ExaminationScreen(),
    ),
  );
} else if (item == 'Alerts') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) => const AlertsScreen(),
    ),
  );
} else if (item != 'Home') {
    _showMessage(
      this.context,
      '$item selected',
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

Widget _wrongBlockCard() {
  return DottedBorder(
    options: const RoundedRectDottedBorderOptions(
      radius: Radius.circular(15),
      color: Color(0xFFB42318),
      strokeWidth: 1.8,
      dashPattern: [4, 4],
      padding: EdgeInsets.zero,
    ),
    child: Container(
      width: double.infinity,
      height: 275,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Schedule not available',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFB42318),
            ),
          ),

          const SizedBox(height: 30),

          Text(
<<<<<<< HEAD
            'You are not assigned to a block yet. Your block and '
'schedule are set by the admin from the enrollment list, '
'so no classes are shown. Contact the CICS admin office '
'if you think this is a mistake.',
=======
            'Block $_currentBlock does not match an '
'enrolled block, so no classes are shown.',
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: darkBlue,
              height: 1.5,
            ),
          ),
        ],
      ),
    ),
  );
}

<<<<<<< HEAD
  // EXPLORE ROAM GRID (auto-fits the screen width)
  Widget _exploreCards() {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        mainAxisExtent: 120,
      ),
      children: [
        _exploreCard(
          title: 'Schedule',
          description: 'See your daily and weekly classes',
          onTap: _openSchedule,
        ),
        _exploreCard(
          title: 'Floor Map',
          description: 'Locate a room by floor',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const FloorMapScreen(),
              ),
            );
          },
        ),
        _exploreCard(
          title: 'Examination',
          description: 'See your scheduled exams',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ExaminationScreen(),
              ),
            );
          },
        ),
        _exploreCard(
          title: 'Roam Alert',
          description: 'Read changes and announcements',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AlertsScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  // SECTION HEADING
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
              // ROAM HEADER
              Container(
                width: double.infinity,
                height: 68,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                ),
                decoration: const BoxDecoration(
                  color: headerColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: Row(
                  children: [
                    Image.asset(
  'assets/images/roam_logo_white_header.png',
  width: 125,
  height: 44,
  fit: BoxFit.contain,
),

                    const Spacer(),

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

              // MAIN DASHBOARD
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    18, 20, 18, 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
<<<<<<< HEAD
                        maxWidth: 1100,
=======
                        maxWidth: 460,
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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

                          const SizedBox(height: 4),

                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '$_displayName!',
                              style: GoogleFonts.poppins(
                                fontSize: 49,
                                fontWeight: FontWeight.w800,
                                color: darkBlue,
                                height: 1.1,
                              ),
                            ),
                          ),

                          const SizedBox(height: 7),

                          // STUDENT BADGE
                          Container(
                            width: 100,
                            height: 25,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius:
                                  BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Student',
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

                          if (!_hasValidBlock)
  _wrongBlockCard()
else
  Container(
    height: 275,
    padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius:
                                  BorderRadius.circular(15),
                              border: Border.all(
                                color: darkBlue,
                              ),
                            ),
                            child: _isLoadingClasses
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                  )
                                : _classes.isEmpty
                                    ? Center(
                                        child: Text(
                                          'No classes scheduled for $_currentBlock.',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: Colors.white,
                                          ),
                                        ),
                                      )
                                    : Scrollbar(
                                        controller: _classScrollController,
                                        thumbVisibility: true,
                                        thickness: 8,
                                        radius: const Radius.circular(10),
                                        child: ListView.builder(
                                          controller: _classScrollController,
                                          primary: false,
                                          padding: const EdgeInsets.only(
                                            right: 10,
                                          ),
                                          itemCount: _classes.length,
                                          itemBuilder: (context, index) {
                                            final session = _classes[index];
                                            final timeRange = formatMinuteRange(
                                              session.startMinute,
                                              session.endMinute,
                                            );
                                            final roomCode =
                                                session.roomCode ?? 'TBA';
                                            final todayIndex =
                                                DateTime.now().weekday - 1;
                                            final dayPrefix =
                                                session.dayOfWeek == todayIndex
                                                    ? ''
                                                    : '${_dayNames[session.dayOfWeek]} · ';

                                            return _classCard(
                                              subject: session.subject,
                                              schedule:
                                                  '$dayPrefix$timeRange · $roomCode',
                                              onTap: () {
                                                _showClassDetails(
                                                  subject: session.subject,
                                                  room: roomCode,
                                                  time: timeRange,
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ),
                          ),

                          const SizedBox(height: 20),

                          // EXPLORE ROAM
                          _sectionTitle('EXPLORE ROAM'),

                          const SizedBox(height: 10),

<<<<<<< HEAD
                          _exploreCards(),
=======
                          Row(
                            children: [
                              Expanded(
                                child: _exploreCard(
                                  title: 'Schedule',
                                  description:
                                      'See your daily and weekly classes',
                                 onTap: _openSchedule,
                                ),
                              ),

                              const SizedBox(width: 20),

                              Expanded(
                                child: _exploreCard(
                                  title: 'Floor Map',
                                  description:
                                      'Locate a room by floor',
                                  onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const FloorMapScreen(),
    ),
  );
},
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          Row(
                            children: [
                              Expanded(
                                child: _exploreCard(
                                  title: 'Examination',
                                  description:
                                      'See your scheduled exams',
                                  onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ExaminationScreen(),
    ),
  );
},
                                ),
                              ),

                              const SizedBox(width: 20),

                              Expanded(
                                child: _exploreCard(
                                  title: 'Roam Alert',
                                  description:
                                      'Read changes and announcements',
                                  onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AlertsScreen(),
    ),
  );
},
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          Row(
                            children: [
                              Expanded(
                                child: _exploreCard(
                                  title: 'Rooms',
                                  description:
                                      'Check availability and reserve',
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const FacultyRoomsScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              const SizedBox(width: 20),

                              Expanded(
                                child: _exploreCard(
                                  title: 'My Requests',
                                  description:
                                      'Track pending and approved requests',
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const FacultyRoomsScreen(
                                          initialPage: 'bookings',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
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
