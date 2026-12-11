
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/class_session.dart';
import '../services/auth_service.dart';
import '../services/room_service.dart';
import '../services/supabase_config.dart';

class FacultyScheduleScreen extends StatefulWidget {
  const FacultyScheduleScreen({super.key});

  @override
  State<FacultyScheduleScreen> createState() =>
      _FacultyScheduleScreenState();
}

class _FacultyScheduleScreenState
    extends State<FacultyScheduleScreen> {
  static const Color primary = Color(0xFF2B6D86);
  static const Color darkBlue = Color(0xFF17485F);
  static const Color header = Color(0xFF4385A0);

  bool _isWeekView = true;
  int _selectedDay = 0;
  bool _isLoading = false;
  String? _loadError;

  final List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final List<String> _shortDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  final Map<String, List<Map<String, String>>> _schedule = {
    'Monday': [],
    'Tuesday': [],
    'Wednesday': [],
    'Thursday': [],
    'Friday': [],
    'Saturday': [],
    'Sunday': [],
  };

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    if (!SupabaseConfig.isInitialized) return;

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      String needle = '';
      if (AuthService.instance.currentUser != null) {
        try {
          final profile = await AuthService.instance.getCurrentProfile();
          needle = (profile?.fullName ?? '').trim().toLowerCase();
        } catch (_) {
          needle = '';
        }
      }

      final all = await RoomService.instance.getAllSchedules();
      if (!mounted) return;

      final filtered = all.where((session) {
        final inst = session.instructor.trim().toLowerCase();
        if (needle.isEmpty) return true;
        return inst == needle ||
            inst.contains(needle) ||
            needle.contains(inst);
      }).toList();

      final grouped = <String, List<Map<String, String>>>{
        for (final day in _days) day: [],
      };
      for (final session in filtered) {
        if (session.dayOfWeek < 0 || session.dayOfWeek >= _days.length) continue;
        grouped[_days[session.dayOfWeek]]!.add({
          'subject': session.subject,
          'time': formatMinuteRange(session.startMinute, session.endMinute),
          'room': session.roomCode ?? 'TBA',
          'block': session.block,
        });
      }

      setState(() {
        for (final day in _days) {
          _schedule[day] = grouped[day]!;
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load schedule: $e';
        _isLoading = false;
      });
    }
  }

  // DAY AND WEEK BUTTONS
  Widget _viewButton({
    required String title,
    required bool selected,
    required double width,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: 37,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? darkBlue : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? darkBlue : header,
          ),
        ),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : darkBlue,
          ),
        ),
      ),
    );
  }

  // MONDAY TO SUNDAY SELECTOR
  Widget _daySelector() {
    return Row(
      children: [
        for (int i = 0; i < _shortDays.length; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDay = i;
                });
              },
              child: Container(
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _selectedDay == i
                      ? darkBlue
                      : Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: header),
                ),
                child: Text(
                  _shortDays[i],
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _selectedDay == i
                        ? Colors.white
                        : darkBlue,
                  ),
                ),
              ),
            ),
          ),

          if (i < _shortDays.length - 1)
            const SizedBox(width: 5),
        ],
      ],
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
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  "Room ${item['room']} at ${item['time']}",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  item['block']!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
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
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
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

  // FACULTY CLASS CARD
  Widget _classCard(Map<String, String> item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(
            color: header,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            _showClassDetails(item);
          },
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              minHeight: 75,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 15,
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
                          fontSize: 13,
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
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                const Icon(
                  Icons.arrow_forward,
                  color: header,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // EMPTY CLASS SCHEDULE
  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: header),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            color: primary,
            size: 32,
          ),

          const SizedBox(height: 12),

          Text(
            'No scheduled classes',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: darkBlue,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'You have no classes for this day.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: darkBlue,
            ),
          ),
        ],
      ),
    );
  }

  // DAY SECTION
  Widget _daySection(String day) {
    final classes = _schedule[day] ?? [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day.toUpperCase(),
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: darkBlue,
            ),
          ),

          const SizedBox(height: 10),

          if (classes.isEmpty)
            _emptyState()
          else
            ...classes.map(_classCard),
        ],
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
            children: [
              // HEADER
              Container(
                height: 68,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                ),
                decoration: const BoxDecoration(
                  color: header,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(26),
                    bottomRight: Radius.circular(26),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),

                    Text(
                      'Schedule',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // MAIN CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // TITLE
                      Text(
                        'Class',
                        style: GoogleFonts.poppins(
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                          color: primary,
                          height: 1.05,
                        ),
                      ),

                      Text(
                        'Schedule',
                        style: GoogleFonts.poppins(
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                          color: darkBlue,
                          height: 1.05,
                        ),
                      ),

                      const SizedBox(height: 22),

                      // DAY AND WEEK TOGGLE
                      Row(
                        children: [
                          _viewButton(
                            title: 'Day',
                            selected: !_isWeekView,
                            width: 80,
                            onTap: () {
                              setState(() {
                                _isWeekView = false;
                              });
                            },
                          ),

                          const SizedBox(width: 14),

                          _viewButton(
                            title: 'Week',
                            selected: _isWeekView,
                            width: 115,
                            onTap: () {
                              setState(() {
                                _isWeekView = true;
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      if (_isLoading) ...[
                        const Padding(
                          padding: EdgeInsets.only(top: 50),
                          child: Center(
                            child: CircularProgressIndicator(color: primary),
                          ),
                        ),
                      ] else if (_loadError != null) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 30),
                          child: Center(
                            child: Column(
                              children: [
                                Text(
                                  _loadError!,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: const Color(0xFFB42318),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _loadSchedule,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ] else ...[
                        // DAY VIEW
                        if (!_isWeekView) ...[
                          _daySelector(),

                          const SizedBox(height: 18),

                          _daySection(
                            _days[_selectedDay],
                          ),
                        ],

                        // WEEK VIEW
                        if (_isWeekView) ...[
                          if (_days.every((day) => _schedule[day]!.isEmpty))
                            _emptyState()
                          else
                            ..._days
                                .where(
                                  (day) =>
                                      _schedule[day]!.isNotEmpty,
                                )
                                .map(_daySection),
                        ],
                      ],

                      const SizedBox(height: 20),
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
