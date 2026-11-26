import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// EXAM DATA MODEL
class ExamItem {
  final String code;
  final String subject;
  final String time;
  final String room;
  final String proctor;

  const ExamItem({
    required this.code,
    required this.subject,
    required this.time,
    required this.room,
    this.proctor = 'To be announced',
  });
}

class ExaminationScreen extends StatefulWidget {
  const ExaminationScreen({super.key});

  @override
  State<ExaminationScreen> createState() =>
      _ExaminationScreenState();
}

class _ExaminationScreenState
    extends State<ExaminationScreen> {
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

  // SAMPLE EXAM SCHEDULE
  final Map<String, List<ExamItem>> _exams = {
    'Monday': [
      ExamItem(
        code: 'IT 331',
        subject: 'Application Development',
        time: '8:00–9:30 AM',
        room: 'CICS 401',
      ),
      ExamItem(
        code: 'IT 321',
        subject: 'Human-computer Interaction',
        time: '9:30–10:00 AM',
        room: 'CICS 401',
      ),
    ],
    'Tuesday': [
      ExamItem(
        code: 'GEd',
        subject: 'The Contemporary World',
        time: '8:00–9:30 AM',
        room: 'CICS 401',
      ),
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
    required VoidCallback onTap,
    required double width,
  }) {
    return SizedBox(
      width: width,
      height: 36,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              selected ? darkBlue : Colors.white,
          foregroundColor:
              selected ? Colors.white : darkBlue,
          elevation: 0,
          padding: EdgeInsets.zero,
          side: BorderSide(
            color: selected ? darkBlue : header,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // DAY AND DATE SELECTOR
  Widget _daySelector() {
    return Row(
      children: List.generate(
        _shortDays.length,
        (index) {
          final selected = _selectedDay == index;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: index == 6 ? 0 : 5,
              ),
              child: Material(
                color: selected
                    ? darkBlue
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                  side: BorderSide(
                    color: selected ? darkBlue : header,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () {
                    setState(() {
                      _selectedDay = index;
                    });
                  },
                  child: SizedBox(
                    height: 49,
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Text(
                          _shortDays[index],
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : darkBlue,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          '${_dates[index]}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : darkBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // EXAM DETAILS POP-UP
  void _showExamDetails(ExamItem item) {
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.code} - ${item.subject}',
                  style: GoogleFonts.poppins(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Room ${item.room} at ${item.time}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Proctor: ${item.proctor}',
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

  // EXAM CARD
  Widget _examCard(ExamItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(
            color: header,
            width: 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            _showExamDetails(item);
          },
          child: Container(
            constraints: const BoxConstraints(
              minHeight: 74,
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
                        '${item.code} - ${item.subject}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: darkBlue,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        '${item.time} · ${item.room}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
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
                  size: 23,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // EXAMS GROUPED BY DAY
  Widget _daySection(String day) {
    final exams = _exams[day] ?? [];

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          day.toUpperCase(),
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: darkBlue,
          ),
        ),

        const SizedBox(height: 12),

        if (exams.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(18),
              border: Border.all(color: header),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.event_available_outlined,
                  size: 42,
                  color: primary,
                ),

                const SizedBox(height: 12),

                Text(
                  'No scheduled exams',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'You have no exams for this day.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: primary,
                  ),
                ),
              ],
            ),
          )
        else
          ...exams.map(_examCard),

        const SizedBox(height: 8),
      ],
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

                      const SizedBox(height: 8),

                      if (_isWeekView) ...[
                        const Divider(
                          color: Color(0xFF9DBFCB),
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

                      // DAY VIEW
                      if (!_isWeekView) ...[
                        _daySelector(),

                        const SizedBox(height: 20),

                        _daySection(
                          _days[_selectedDay],
                        ),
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
