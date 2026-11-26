
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FacultyExaminationScreen extends StatefulWidget {
  const FacultyExaminationScreen({super.key});

  @override
  State<FacultyExaminationScreen> createState() =>
      _FacultyExaminationScreenState();
}

class _FacultyExaminationScreenState
    extends State<FacultyExaminationScreen> {
  static const Color primary = Color(0xFF2B6D86);
  static const Color darkBlue = Color(0xFF17485F);
  static const Color header = Color(0xFF4385A0);

  bool _isWeekView = true;
  int _selectedDay = 0;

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

  final List<int> _dates = [
    7, 8, 9, 10, 11, 12, 13,
  ];

  // SAMPLE FACULTY EXAM SCHEDULE
  final Map<String, List<Map<String, String>>> _exams = {
    'Monday': [
      {
        'subject': 'IT 331 - Application Development',
        'time': '8:00–9:30 AM',
        'room': 'CICS 401',
        'role': 'My course',
        'proctor': 'To be announced',
      },
      {
        'subject': 'IT 321 - Human-computer Interaction',
        'time': '9:30–10:00 AM',
        'room': 'CICS 401',
        'role': 'My course',
        'proctor': 'To be announced',
      },
    ],
    'Tuesday': [
      {
        'subject': 'GEd - The Contemporary World',
        'time': '8:00–9:30 AM',
        'room': 'CICS 401',
        'role': 'Proctor',
        'proctor': 'Mr. John Glenn Manalo',
      },
    ],
    'Wednesday': [],
    'Thursday': [],
    'Friday': [],
    'Saturday': [],
    'Sunday': [],
  };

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

  // DATE SELECTOR
  Widget _dateSelector() {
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
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _selectedDay == i
                      ? darkBlue
                      : Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: header),
                ),
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    Text(
                      _shortDays[i],
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _selectedDay == i
                            ? Colors.white
                            : darkBlue,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      '${_dates[i]}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _selectedDay == i
                            ? Colors.white
                            : darkBlue,
                      ),
                    ),
                  ],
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

  // MY COURSE / PROCTOR BADGE
  Widget _roleBadge(String role) {
    return Container(
      width: 78,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: primary,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        role,
        style: GoogleFonts.poppins(
          fontSize: 9,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }

  // EXAM DETAILS POP-UP
  void _showExamDetails(Map<String, String> exam) {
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
                  exam['subject']!,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  "Room ${exam['room']} at ${exam['time']}",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "Proctor: ${exam['proctor']}",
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

  // FACULTY EXAM CARD
  Widget _examCard(Map<String, String> exam) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(19),
          side: const BorderSide(
            color: header,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            _showExamDetails(exam);
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              18, 14, 18, 6,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        exam['subject']!,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: darkBlue,
                        ),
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

                const SizedBox(height: 4),

                Text(
                  "${exam['time']} · ${exam['room']}",
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: primary,
                  ),
                ),

                const SizedBox(height: 4),

                Align(
                  alignment: Alignment.centerRight,
                  child: _roleBadge(exam['role']!),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // EMPTY EXAM SCHEDULE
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
            Icons.event_available_outlined,
            color: primary,
            size: 32,
          ),

          const SizedBox(height: 12),

          Text(
            'No scheduled exams',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: darkBlue,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'You have no exams for this day.',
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
    final exams = _exams[day] ?? [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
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

          if (exams.isEmpty)
            _emptyState()
          else
            ...exams.map(_examCard),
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
                      'Examination',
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
                        'Exam',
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

                      const SizedBox(height: 22),

                      // MONTH AND YEAR
                      Text(
                        'December 2026',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: darkBlue,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // DAY VIEW
                      if (!_isWeekView) ...[
                        _dateSelector(),

                        const SizedBox(height: 25),

                        _daySection(
                          _days[_selectedDay],
                        ),
                      ],

                      // WEEK VIEW
                      if (_isWeekView) ...[
                        const Divider(
                          color: Color(0xFFA3C4CF),
                          thickness: 1,
                        ),

                        const SizedBox(height: 10),

                        ..._days
                            .where(
                              (day) =>
                                  _exams[day]!.isNotEmpty,
                            )
                            .map(_daySection),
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
