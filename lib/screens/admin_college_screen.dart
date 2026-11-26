import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_profile_screen.dart';
import 'admin_approvals_screen.dart';
import 'admin_selectors.dart';

class AdminClassSession {
  String subject;
  String instructor;
  String room;
  int day;
  int start;
  int end;
  bool updated;

  AdminClassSession({
    required this.subject,
    required this.instructor,
    required this.room,
    required this.day,
    required this.start,
    required this.end,
    this.updated = false,
  });
}

class AdminStudent {
  String name;
  String id;
  String block;

  AdminStudent(this.name, this.id, this.block);
}

class AdminCollegeScreen extends StatefulWidget {
  final String initialPage;

  const AdminCollegeScreen({
    super.key,
    this.initialPage = 'programs',
  });

  @override
  State<AdminCollegeScreen> createState() =>
      _AdminCollegeScreenState();
}

class _AdminCollegeScreenState
    extends State<AdminCollegeScreen> {
  static const primary = Color(0xFF2E6E8E);
  static const dark = Color(0xFF1B4B66);
  static const border = Color(0xFF81A9BE);
  static const muted = Color(0xFF57788A);
  static const panelBlue = Color(0xFFEAF6FC);
  static const red = Color(0xFFA13232);

  final days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  final instructors = [
    'Mr. Manalo',
    'Prof. Reyes',
    'Prof. Santos',
    'Prof. Cruz',
    'Prof. Lim',
  ];

  final subjects = [
    'IT 331 – Application Development',
    'IT 321 – Human-Computer Interaction',
    'GEd – The Contemporary World',
    'CS 301 – Algorithms',
    'CS 205 – Data Structures',
    'IT 220 – Networking',
  ];

  final rooms = [
    'CICS 101',
    'CICS 102',
    'CICS 103',
    'CICS 104',
    'CICS 105',
    'CICS 106',
    'CICS 201',
    'CICS 202',
    'LAB 1',
    'LAB 2',
    'LAB 3',
    'LAB 4',
    'LAB 5',
    'LAB 6',
    'CICS 401',
    'Physics Lab',
    'SMART Room',
    'EDL',
    'ITL',
    'CICS 501',
    'CICS 502',
    'CICS 503',
    'CICS 504',
    'CICS 505',
    'CICS 506',
  ];

  final programs = [
    'BS Computer Science',
    'BS Information Technology',
  ];

  final blockCounts = [
    [3, 2, 3, 2],
    [3, 3, 3, 3],
  ];

  final studentCounts = [
    [105, 98, 96, 93],
    [120, 118, 117, 113],
  ];

  final conflictCounts = [
    [0, 0, 2, 0],
    [0, 0, 1, 0],
  ];

  static final Map<String, List<AdminClassSession>>
      schedules = {
    'CS 3103': [
      AdminClassSession(
        subject: 'IT 331 – Application Development',
        instructor: 'Mr. Manalo',
        room: 'CICS 401',
        day: 0,
        start: 480,
        end: 570,
      ),
      AdminClassSession(
        subject: 'IT 321 – Human-Computer Interaction',
        instructor: 'Mr. Manalo',
        room: 'CICS 401',
        day: 0,
        start: 570,
        end: 600,
      ),
      AdminClassSession(
        subject: 'IT 331 – Application Development',
        instructor: 'Mr. Manalo',
        room: 'LAB 2',
        day: 1,
        start: 780,
        end: 960,
        updated: true,
      ),
      AdminClassSession(
        subject: 'GEd – The Contemporary World',
        instructor: 'Prof. Reyes',
        room: 'CICS 401',
        day: 2,
        start: 480,
        end: 570,
      ),
    ],
  };

  static final Map<String, List<AdminStudent>>
      studentRecords = {
    'CS 3103': [
      AdminStudent('Yela Cueto', '2023-01245', 'CS 3103'),
      AdminStudent('Marco Dela Cruz', '2023-01301', 'CS 3103'),
      AdminStudent('Ana Lim', '2023-01188', 'CS 3104'),
      AdminStudent('Paola Reyes', '2023-01410', 'CS 3103'),
      AdminStudent('Jules Navarro', '2023-01377', 'CS 3103'),
      AdminStudent('Mika Santos', '2023-01299', 'CS 3103'),
      AdminStudent('Carlo Bautista', '2023-01322', 'CS 3103'),
      AdminStudent('Dana Flores', '2023-01456', 'CS 3103'),
    ],
  };

  String _page = 'programs';
  int _program = 0;
  int _year = 3;
  String _block = 'CS 3103';

  bool _studentsTab = false;
  bool _timetable = false;
  bool _menuOpen = false;

  String _search = '';
  String _studentFilter = 'All students';

  final _timeScroll = ScrollController();

  List<AdminClassSession> get _sessions =>
      schedules.putIfAbsent(_block, () => []);

  List<AdminStudent> get _students =>
      studentRecords.putIfAbsent(_block, () => []);

  String get _yearLabel =>
      ['1st', '2nd', '3rd', '4th'][_year - 1];

  @override
  void initState() {
    super.initState();

    if (widget.initialPage != 'programs') {
      _page = 'block';

      if (widget.initialPage == 'missing') {
        _block = 'CS 3104';
      }

      if (widget.initialPage == 'wrong') {
        _studentsTab = true;
        _studentFilter = 'Wrong Block';
      }

      if (widget.initialPage == 'add') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _editSchedule();
        });
      }
    }
  }

  @override
  void dispose() {
    _timeScroll.dispose();
    super.dispose();
  }

  TextStyle _style(
    double size, {
    Color color = dark,
    FontWeight weight = FontWeight.w400,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      color: color,
      fontWeight: weight,
    );
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primary,
      ),
    );
  }

  String _time(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:'
        '${minute.toString().padLeft(2, '0')} '
        '${hour < 12 ? 'AM' : 'PM'}';
  }

  String _range(int start, int end) {
    final a = _time(start);
    final b = _time(end);

    if ((start < 720) == (end < 720)) {
      return '${a.substring(0, a.length - 3)}–$b';
    }

    return '$a–$b';
  }

  Widget _button(
    String label,
    VoidCallback? action, {
    bool filled = true,
  }) {
    return ElevatedButton(
      onPressed: action,
      style: ElevatedButton.styleFrom(
        backgroundColor: filled ? dark : Colors.white,
        foregroundColor: filled ? Colors.white : dark,
        disabledBackgroundColor: const Color(0xFFD5E6EE),
        disabledForegroundColor: muted,
        elevation: 0,
        minimumSize: const Size(90, 40),
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 10,
        ),
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(fontSize: 14),
      ),
    );
  }

  Widget _badge(
    String label, {
    bool conflict = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: conflict
            ? const Color(0xFFFCE7E5)
            : const Color(0xFFDFF3EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: _style(
          12,
          color: conflict
              ? red
              : const Color(0xFF1B684D),
        ),
      ),
    );
  }

  Widget _panel(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: panelBlue,
        border: Border.all(
          color: const Color(0xFF4385A0),
          width: 3,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 5,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _summary(
    String value,
    String label,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F9FC),
        border: Border.all(color: primary),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 4,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: _style(
              36,
              weight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: _style(15, color: muted),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    List<List<String>> values,
  ) {
    return Row(
      children: [
        for (int i = 0; i < values.length; i++) ...[
          if (i != 0) const SizedBox(width: 24),
          Expanded(
            child: _summary(values[i][0], values[i][1]),
          ),
        ],
      ],
    );
  }

  Widget _table(
    List<String> headers,
    List<List<Widget>> rows, {
    double rowHeight = 84,
    Map<int, TableColumnWidth>? widths,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        columnWidths: widths,
        defaultVerticalAlignment:
            TableCellVerticalAlignment.middle,
        border: const TableBorder(
          horizontalInside: BorderSide(
            color: Color(0xFFDDEAF0),
          ),
        ),
        children: [
          TableRow(
            decoration: const BoxDecoration(
              color: Color(0xFFE2EFF5),
            ),
            children: headers.map((heading) {
              return Padding(
                padding: const EdgeInsets.symmetric(
  horizontal: 10,
  vertical: 16,
),
                child: Text(
                  heading,
                  style: _style(
                    14,
                    weight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
          for (int i = 0; i < rows.length; i++)
            TableRow(
              decoration: BoxDecoration(
                color: i.isEven
                    ? Colors.white
                    : const Color(0xFFF8FBFC),
              ),
              children: rows[i].map((cell) {
                return Container(
                  constraints: BoxConstraints(
                    minHeight: rowHeight,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  alignment: Alignment.centerLeft,
                  child: cell,
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _cell(
    String value, {
    bool bold = false,
    Color color = dark,
  }) {
    return Text(
      value,
      style: _style(
        14,
        color: color,
        weight: bold
            ? FontWeight.w600
            : FontWeight.w400,
      ),
    );
  }

  // BREADCRUMB NAVIGATION
  Widget _breadcrumb() {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Home', style: _style(16)),
        ),
        Text('/', style: _style(16, color: muted)),
        TextButton(
          onPressed: () {
            setState(() {
              _page = 'programs';
            });
          },
          child: Text(
            'College Programs',
            style: _style(
              16,
              weight: _page == 'programs'
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
        ),
        if (_page != 'programs') ...[
          Text('/', style: _style(16, color: muted)),
          Text(programs[_program], style: _style(16)),
          Text('/', style: _style(16, color: muted)),
          TextButton(
            onPressed: () {
              setState(() {
                _page = 'year';
              });
            },
            child: Text(
              'Year $_year',
              style: _style(16),
            ),
          ),
        ],
        if (_page == 'block') ...[
          Text('/', style: _style(16, color: muted)),
          Text(
            _block,
            style: _style(
              16,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  // COLLEGE PROGRAMS
  Widget _programCard(int index) {
    final totalBlocks = blockCounts[index]
        .reduce((a, b) => a + b);

    final totalStudents = studentCounts[index]
        .reduce((a, b) => a + b);

    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            programs[index],
            style: _style(
              36,
              color: primary,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '4 years · $totalBlocks blocks · '
            '$totalStudents students',
            style: _style(14, color: muted),
          ),
          const SizedBox(height: 18),
          _summaryRow([
            ['$totalBlocks', 'Blocks'],
            ['$totalStudents', 'Students'],
          ]),
          const SizedBox(height: 16),
          _table(
            ['Year', 'Blocks', 'Students', 'Conflicts', ''],
            List.generate(4, (i) {
              final conflicts = conflictCounts[index][i];

              return [
                _cell('Year ${i + 1}'),
                _cell('${blockCounts[index][i]}'),
                _cell('${studentCounts[index][i]}'),
                _badge(
                  '$conflicts ${conflicts == 1 ? 'conflict' : 'conflicts'}',
                  conflict: conflicts > 0,
                ),
                _button('Open', () {
                  setState(() {
                    _program = index;
                    _year = i + 1;
                    _page = 'year';
                  });
                }),
              ];
            }),
            widths: const {
  0: FlexColumnWidth(1),
  1: FlexColumnWidth(1),
  2: FlexColumnWidth(1.2),
  3: FlexColumnWidth(1.8),
  4: FlexColumnWidth(1.4),
},
          ),
        ],
      ),
    );
  }

  Widget _programsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'College Programs',
          style: _style(
            72,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 30),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _programCard(0)),
            const SizedBox(width: 24),
            Expanded(child: _programCard(1)),
          ],
        ),
      ],
    );
  }

  // YEAR AND BLOCK SELECTION
  Widget _yearPage() {
    final count = blockCounts[_program][_year - 1];
    final total = studentCounts[_program][_year - 1];
    final conflicts = conflictCounts[_program][_year - 1];

    final prefix = _program == 0 ? 'CS' : 'IT';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                programs[_program],
                style: _style(
                  58,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            _button('Back to College Programs', () {
              setState(() {
                _page = 'programs';
              });
            }),
          ],
        ),
        Text(
          '$_yearLabel Year — College Blocks',
          style: _style(
            24,
            color: primary,
            weight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'View and manage college blocks.',
          style: _style(16, color: muted),
        ),
        const SizedBox(height: 30),
        _summaryRow([
          ['$count', 'Total Blocks'],
          ['$total', 'Total Students'],
          ['$conflicts', 'Schedule Conflicts'],
        ]),
        const SizedBox(height: 28),
        _panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$_yearLabel Year Blocks',
                style: _style(
                  32,
                  color: primary,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 22),
              _table(
                ['Block', 'Students', 'Conflicts', 'Action'],
                List.generate(count, (i) {
                  final code =
                      '$prefix ${_year}10${i + 1}';

                  final students = total ~/ count +
                      (i < total % count ? 1 : 0);

                  final c = i == 1 ? conflicts : 0;

                  return [
                    _cell(code, bold: true),
                    _cell('$students'),
                    _badge(
                      '$c conflicts',
                      conflict: c > 0,
                    ),
                    _button('Open', () {
                      setState(() {
                        _block = code;
                        _page = 'block';
                        _studentsTab = false;
                        _timetable = false;
                        _studentFilter = 'All students';
                        _search = '';
                      });
                    }),
                  ];
                }),
                rowHeight: 90,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // CLASS SCHEDULE LIST VIEW
  Widget _scheduleList() {
    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Class schedule',
                  style: _style(
                    28,
                    color: primary,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${_sessions.length} class sessions',
                style: _style(14, color: muted),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_sessions.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(65),
              color: Colors.white,
              child: Column(
                children: [
                  const Icon(
                    Icons.event_busy,
                    size: 52,
                    color: primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No class schedule yet',
                    style: _style(
                      24,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _button(
                    'Add class schedule',
                    () => _editSchedule(),
                  ),
                ],
              ),
            )
          else
            _table(
              [
                'Subject',
                'Instructor',
                'Day',
                'Time',
                'Room',
                'Action',
              ],
              _sessions.map((session) {
                return [
                  _cell(session.subject),
                  _cell(session.instructor),
                  _cell(days[session.day].substring(0, 3)),
                  _cell(_range(session.start, session.end)),
                  session.updated
                      ? _badge(
                          '${session.room} · Updated',
                          conflict: true,
                        )
                      : _cell(session.room),
                  _button(
                    'Edit',
                    () => _editSchedule(session),
                  ),
                ];
              }).toList(),
              rowHeight: 100,
              widths: const {
                0: FlexColumnWidth(3),
                1: FlexColumnWidth(1.3),
                2: FlexColumnWidth(0.6),
                3: FlexColumnWidth(1.6),
                4: FlexColumnWidth(1.5),
                5: FlexColumnWidth(1),
              },
            ),
          const SizedBox(height: 18),
          Text(
            '${_sessions.length} sessions · '
            '${_sessions.map((s) => s.subject).toSet().length}'
            ' subjects · Scheduling hours: 8:00 AM–7:00 PM',
            style: _style(14, color: muted),
          ),
        ],
      ),
    );
  }

  // WEEKLY TIMETABLE VIEW
  Widget _weeklyTimetable() {
    const hourHeight = 57.0;

    return _panel(
      Column(
        children: [
          Row(
            children: [
              Text(
                'Weekly timetable',
                style: _style(
                  28,
                  color: primary,
                  weight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '8:00 AM–7:00 PM',
                style: _style(13, color: muted),
              ),
              const SizedBox(width: 12),
              _button('Start at 8 AM', () {
                if (_timeScroll.hasClients) {
                  _timeScroll.jumpTo(0);
                }
              }, filled: false),
              const SizedBox(width: 12),
              _button('Jump to 7 PM', () {
                if (_timeScroll.hasClients) {
                  _timeScroll.jumpTo(
                    _timeScroll.position.maxScrollExtent,
                  );
                }
              }, filled: false),
              const Spacer(),
              Text(
                'Room changes',
                style: _style(13, color: muted),
              ),
              const SizedBox(width: 8),
              _badge('Room changed', conflict: true),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  height: 42,
                  color: const Color(0xFFE2EFF5),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: Center(
                          child: _cell('Time', bold: true),
                        ),
                      ),
                      for (final day in days)
                        Expanded(
                          child: Center(
                            child: _cell(day, bold: true),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 470,
                  child: SingleChildScrollView(
                    controller: _timeScroll,
                    child: SizedBox(
                      height: hourHeight * 11,
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 80,
                            child: Column(
                              children: List.generate(
                                11,
                                (i) => Container(
                                  height: hourHeight,
                                  alignment:
                                      Alignment.topLeft,
                                  padding:
                                      const EdgeInsets.all(8),
                                  child: Text(
                                    _time((i + 8) * 60)
                                        .replaceAll(':00', ''),
                                    style: _style(
                                      12,
                                      color: muted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          for (int day = 0; day < 6; day++)
                            Expanded(
                              child: Stack(
                                children: [
                                  Column(
                                    children: List.generate(
                                      22,
                                      (i) => Container(
                                        height: hourHeight / 2,
                                        decoration:
                                            const BoxDecoration(
                                          border: Border(
                                            left: BorderSide(
                                              color: Color(
                                                0xFFDDEAF0,
                                              ),
                                            ),
                                            bottom: BorderSide(
                                              color: Color(
                                                0xFFDDEAF0,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  for (final session
                                      in _sessions.where(
                                        (s) => s.day == day,
                                      ))
                                    Positioned(
                                      left: 3,
                                      right: 3,
                                      top: (session.start - 480)
                                          / 60 * hourHeight,
                                      height:
                                          (session.end -
                                                  session.start) /
                                              60 * hourHeight,
                                      child: Material(
                                        color: session.updated
                                            ? const Color(
                                                0xFFE2EFF5,
                                              )
                                            : const Color(
                                                0xFFF4F9FC,
                                              ),
                                        shape:
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius
                                                  .circular(7),
                                          side:
                                              const BorderSide(
                                            color: border,
                                          ),
                                        ),
                                        clipBehavior:
                                            Clip.antiAlias,
                                        child: InkWell(
                                          onTap: () =>
                                              _editSchedule(
                                                session,
                                              ),
                                          child: Tooltip(
                                            message:
                                                '${session.subject}\n'
                                                '${session.instructor}\n'
                                                '${_range(session.start, session.end)}'
                                                ' · ${session.room}',
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets
                                                      .all(4),
                                              child: Text(
                                                '${session.subject}\n'
                                                '${session.instructor}\n'
                                                '${_range(session.start, session.end)}'
                                                ' · ${session.room}'
                                                '${session.updated ? ' · Updated' : ''}',
                                                overflow:
                                                    TextOverflow
                                                        .clip,
                                                style: _style(12),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // EDIT OR ADD CLASS SCHEDULE
  Future<void> _editSchedule([
    AdminClassSession? original,
  ]) async {
    String subject = original?.subject ?? subjects.first;
    String instructor =
        original?.instructor ?? instructors.first;
    String room = original?.room ?? 'CICS 401';

    int day = original?.day ?? 0;
    int start = original?.start ?? 480;
    int end = original?.end ?? 570;

    String? error;

    final times = List.generate(
      23,
      (i) => 480 + i * 30,
    );

    String? checkConflict() {
      if (start >= end) {
        return 'End time must be later than start time.';
      }

      if (start < 480 || end > 1140) {
        return 'Scheduling hours: 8:00 AM–7:00 PM.';
      }

      for (final entry in schedules.entries) {
        for (final session in entry.value) {
          if (identical(session, original)) continue;

          final overlaps = session.day == day &&
              start < session.end &&
              end > session.start;

          if (!overlaps) continue;

          if (session.room == room) {
            return '$room is occupied by ${entry.key} '
                'from ${_time(session.start)} '
                'to ${_time(session.end)}. '
                'Choose another room or time.';
          }

          if (session.instructor == instructor) {
            return '$instructor already has a class '
                'during this time.';
          }

          if (entry.key == _block) {
            return '$_block already has a class '
                'during this time.';
          }
        }
      }

      // Additional sample conflict from the Figma design.
      if (room == 'CICS 401' &&
          day == 0 &&
          start < 600 &&
          end > 510 &&
          !(_block == 'CS 3103' &&
              original != null &&
              original.room == room &&
              original.day == day &&
              original.start == start &&
              original.end == end)) {
        return 'CICS 401 is occupied by CS 3101 '
            'from 8:30 AM to 10:00 AM. '
            'Choose another room or time.';
      }

      return null;
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, update) {
            void change(VoidCallback action) {
              update(() {
                action();
                error = checkConflict();
              });
            }

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(
                  color: primary,
                  width: 2,
                ),
              ),
              child: SizedBox(
                width: 730,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        original == null
                            ? 'Add Class Schedule'
                            : 'Edit Class Schedule',
                        style: _style(
                          28,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _dropdown<String>(
                        'Subject',
                        subject,
                        subjects,
                        (v) => change(() => subject = v),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _dropdown<String>(
                              'Instructor',
                              instructor,
                              instructors,
                              (v) => change(
                                () => instructor = v,
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _dropdown<String>(
                              'Room',
                              room,
                              rooms,
                              (v) => change(() => room = v),
                              invalid: error != null,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _dropdown<int>(
                              'Day',
                              day,
                              List.generate(6, (i) => i),
                              (v) => change(() => day = v),
                              display: (v) => days[v],
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _dropdown<int>(
                              'Start time',
                              start,
                              times,
                              (v) => change(() => start = v),
                              display: _time,
                              invalid: error != null,
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _dropdown<int>(
                              'End time',
                              end,
                              times,
                              (v) => change(() => end = v),
                              display: _time,
                              invalid: error != null,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: error == null
                              ? const Color(0xFFF4F9FC)
                              : const Color(0xFFFCE7E5),
                          borderRadius:
                              BorderRadius.circular(9),
                        ),
                        child: Text(
                          error ??
                              'The system checks room, '
                              'instructor and block availability '
                              'before saving.\n'
                              'Class scheduling hours: '
                              '8:00 AM–7:00 PM.',
                          style: _style(
                            14,
                            color: error == null
                                ? muted
                                : red,
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.end,
                        children: [
                          _button(
                            'Cancel',
                            () => Navigator.pop(
                              dialogContext,
                            ),
                            filled: false,
                          ),
                          const SizedBox(width: 12),
                          _button(
                            'Save Schedule',
                            error != null
                                ? null
                                : () {
                                    final conflict =
                                        checkConflict();

                                    if (conflict != null) {
                                      update(() {
                                        error = conflict;
                                      });
                                      return;
                                    }

                                    setState(() {
                                      if (original == null) {
                                        _sessions.add(
                                          AdminClassSession(
                                            subject: subject,
                                            instructor:
                                                instructor,
                                            room: room,
                                            day: day,
                                            start: start,
                                            end: end,
                                          ),
                                        );
                                      } else {
                                        original.updated =
                                            original.updated ||
                                            original.room !=
                                                room;
                                        original.subject =
                                            subject;
                                        original.instructor =
                                            instructor;
                                        original.room = room;
                                        original.day = day;
                                        original.start = start;
                                        original.end = end;
                                      }
                                    });

                                    Navigator.pop(
                                      dialogContext,
                                    );

                                    _message(
                                      'Schedule saved. (Demo)',
                                    );
                                  },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _inputDecoration({
    String? hint,
    bool invalid = false,
    Widget? prefix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: invalid ? red : border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: invalid ? red : primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _dropdown<T>(
    String label,
    T value,
    List<T> choices,
    ValueChanged<T> onChanged, {
    String Function(T)? display,
    bool invalid = false,
  }) {

if (label == 'Room' ||
    label == 'Start time' ||
    label == 'End time') {
  return Padding(
    padding: const EdgeInsets.only(bottom: 22),
    child: Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(label, style: _style(14)),
        const SizedBox(height: 8),
        AdminSelectors.field(
          value: display?.call(value) ?? '$value',
          invalid: invalid,
          onTap: () async {
            if (label == 'Room') {
              final selected =
                  await AdminSelectors.selectRoom(
                context,
                selected: value as String,
                rooms: choices.cast<String>(),
              );

              if (mounted && selected != null) {
                onChanged(selected as T);
              }
            } else {
              final selected =
                  await AdminSelectors.selectTime(
                context,
                selected: value as int,
              );

              if (mounted && selected != null) {
                onChanged(selected as T);
              }
            }
          },
        ),
      ],
    ),
  );
}

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty) ...[
            Text(label, style: _style(14)),
            const SizedBox(height: 8),
          ],
          DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            dropdownColor: Colors.white,
            style: _style(14),
            decoration: _inputDecoration(
              invalid: invalid,
            ),
            items: choices.map((choice) {
              return DropdownMenuItem<T>(
                value: choice,
                child: Text(
                  display?.call(choice) ?? '$choice',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ],
      ),
    );
  }

  // STUDENT RECORDS
  Widget _studentsPage() {
    final wrong = _students.where(
      (student) => student.block != _block,
    ).length;

    final total = _block == 'CS 3103'
        ? 24 + _students.length
        : _students.length;

    final filtered = _students.where((student) {
      final matchesSearch =
          student.name.toLowerCase().contains(
                _search.toLowerCase(),
              ) ||
          student.id.contains(_search);

      final isWrong = student.block != _block;

      final matchesStatus =
          _studentFilter == 'All students' ||
          (_studentFilter == 'Wrong Block' && isWrong) ||
          (_studentFilter == 'Enrolled' && !isWrong);

      return matchesSearch && matchesStatus;
    }).toList();

    return Column(
      children: [
        _summaryRow([
          ['$total', 'Total students'],
          ['${total - wrong}', 'Enrolled students'],
          ['$wrong', 'Incorrect block assignments'],
        ]),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: TextFormField(
                initialValue: _search,
                style: _style(14),
                decoration: _inputDecoration(
                  hint: 'Search by student name or ID',
                  prefix: const Icon(
                    Icons.search,
                    color: muted,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _search = value;
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 3,
              child: _dropdown<String>(
                '',
                _studentFilter,
                ['All students', 'Enrolled', 'Wrong Block'],
                (value) {
                  setState(() {
                    _studentFilter = value;
                  });
                },
                display: (value) => 'Status: $value',
              ),
            ),
          ],
        ),
        _panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _table(
                [
                  'Student Name',
                  'Student ID',
                  'Entered Block',
                  'Status',
                  'Action',
                ],
                filtered.map((student) {
                  final isWrong =
                      student.block != _block;

                  return [
                    _cell(student.name, bold: true),
                    _cell(student.id),
                    _cell(
                      student.block,
                      color: isWrong ? red : dark,
                    ),
                    _badge(
                      isWrong ? 'Wrong Block' : 'Enrolled',
                      conflict: isWrong,
                    ),
                    isWrong
                        ? _button(
                            'Review',
                            () => _reviewStudent(student),
                          )
                        : _cell('—'),
                  ];
                }).toList(),
                rowHeight: 48,
                widths: const {
                  0: FlexColumnWidth(2),
                  1: FlexColumnWidth(1.4),
                  2: FlexColumnWidth(1.3),
                  3: FlexColumnWidth(1.5),
                  4: FlexColumnWidth(1),
                },
              ),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      'No matching student records.',
                      style: _style(15, color: muted),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                'Showing ${filtered.length} of $total students',
                style: _style(14, color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // REVIEW WRONG BLOCK
  void _reviewStudent(AdminStudent student) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Review block assignment',
            style: _style(
              24,
              weight: FontWeight.w700,
            ),
          ),
          content: SizedBox(
            width: 460,
            child: Text(
              'Student: ${student.name}\n'
              'Student ID: ${student.id}\n'
              'Entered block: ${student.block}\n'
              'Assigned block: $_block\n\n'
              'Correct this student’s block assignment?',
              style: _style(15).copyWith(height: 1.8),
            ),
          ),
          actions: [
            _button(
              'Cancel',
              () => Navigator.pop(dialogContext),
              filled: false,
            ),
            _button('Correct block', () {
              setState(() {
                student.block = _block;
              });

              Navigator.pop(dialogContext);
              _message('Block assignment updated. (Demo)');
            }),
          ],
        );
      },
    );
  }

  // ADD STUDENT
  void _addStudent() {
    String name = '';
    String id = '';
    String? error;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, update) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                'Add Student',
                style: _style(
                  26,
                  weight: FontWeight.w700,
                ),
              ),
              content: SizedBox(
                width: 450,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text('Full name', style: _style(14)),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: _inputDecoration(),
                      onChanged: (value) => name = value,
                    ),
                    const SizedBox(height: 16),
                    Text('Student ID', style: _style(14)),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: _inputDecoration(),
                      onChanged: (value) => id = value,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Assigned block: $_block',
                      style: _style(14),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        error!,
                        style: _style(12, color: red),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                _button(
                  'Cancel',
                  () => Navigator.pop(dialogContext),
                  filled: false,
                ),
                _button('Add Student', () {
                  if (name.trim().isEmpty ||
                      id.trim().isEmpty) {
                    update(() {
                      error = 'Please complete all fields.';
                    });
                    return;
                  }

                  final duplicate = studentRecords.values
                      .expand((records) => records)
                      .any((student) => student.id == id.trim());

                  if (duplicate) {
                    update(() {
                      error = 'Student ID already exists.';
                    });
                    return;
                  }

                  setState(() {
                    _students.add(
                      AdminStudent(
                        name.trim(),
                        id.trim(),
                        _block,
                      ),
                    );
                  });

                  Navigator.pop(dialogContext);
                  _message('Student added. (Demo)');
                }),
              ],
            );
          },
        );
      },
    );
  }

  // BLOCK DETAILS
  Widget _blockPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Block $_block',
                    style: _style(
                      60,
                      weight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${programs[_program]} – $_yearLabel Year',
                    style: _style(
                      20,
                      color: primary,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            _button(
              _studentsTab
                  ? 'Add Student'
                  : 'Edit fixed schedule',
              () {
                if (_studentsTab) {
                  _addStudent();
                } else {
                  _editFixedSchedule();
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            SizedBox(
              width: 144,
              child: _button(
                'Schedule',
                () {
                  setState(() {
                    _studentsTab = false;
                  });
                },
                filled: !_studentsTab,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 144,
              child: _button(
                'Students',
                () {
                  setState(() {
                    _studentsTab = true;
                  });
                },
                filled: _studentsTab,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_studentsTab)
          _studentsPage()
        else ...[
          Row(
            children: [
              _button(
                'List View',
                () {
                  setState(() {
                    _timetable = false;
                  });
                },
                filled: !_timetable,
              ),
              const SizedBox(width: 10),
              _button(
                'Timetable View',
                () {
                  setState(() {
                    _timetable = true;
                  });
                },
                filled: _timetable,
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (_timetable)
            _weeklyTimetable()
          else
            _scheduleList(),
        ],
      ],
    );
  }

  void _editFixedSchedule() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Edit fixed schedule',
            style: _style(
              24,
              weight: FontWeight.w700,
            ),
          ),
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final session in _sessions)
                  ListTile(
                    title: Text(
                      session.subject,
                      style: _style(14),
                    ),
                    subtitle: Text(
                      '${days[session.day]} · '
                      '${_range(session.start, session.end)}',
                      style: _style(12, color: muted),
                    ),
                    trailing: _button('Edit', () {
                      Navigator.pop(dialogContext);
                      _editSchedule(session);
                    }),
                  ),
              ],
            ),
          ),
          actions: [
            _button(
              'Close',
              () => Navigator.pop(dialogContext),
              filled: false,
            ),
            _button('Add class', () {
              Navigator.pop(dialogContext);
              _editSchedule();
            }),
          ],
        );
      },
    );
  }

  // COLLEGE NAVIGATION MENU
  Widget _menu() {
    return Container(
      width: 400,
      color: const Color(0xFF4385A0),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              children: [
                for (final item in [
                  'Home',
                  'College',
                  'Examination',
                  'Approvals',
                  'Reports',
                  'Profile',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: item == 'College'
                          ? const Color(0xFF92BBCD)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(40),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 8,
                        ),
                        title: Text(
                          item,
                          style: _style(
                            24,
                            color: item == 'College'
                                ? dark
                                : Colors.white,
                            weight: FontWeight.w700,
                          ),
                        ),
                        trailing: item == 'Approvals'
                            ? _badge('${AdminApprovalsScreen.pendingCount}')
                            : null,
                        onTap: () {
                          setState(() {
                            _menuOpen = false;
                          });

                          if (item == 'Home') {
                            Navigator.pop(context);
                          } else if (item == 'College') {
                            setState(() {
                              _page = 'programs';
                            });
                          } else {
                            Navigator.pop(context, item);
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            'Ms. ${AdminAccount.name}',
            style: _style(
              15,
              color: Colors.white,
              weight: FontWeight.w700,
            ),
          ),
          Text(
            'Administrator · ${AdminAccount.email}',
            style: _style(13, color: Colors.white),
          ),
          TextButton(
            onPressed: () {
  Navigator.pop(context, 'Sign out');
},
            child: Text(
              'Sign out',
              style: _style(13, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // MAIN SCREEN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEAF6FC),
              Color(0xFFCBE8EF),
            ],
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 88,
              color: primary,
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/roam_logo_white_header.png',
                    width: 145,
                    height: 50,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _menuOpen = !_menuOpen;
                      });
                    },
                    icon: const Icon(
                      Icons.menu,
                      color: Color(0xFFA5D5E1),
                      size: 32,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width =
                            constraints.maxWidth < 1250
                                ? 1250.0
                                : constraints.maxWidth;

                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: width,
                            child: SingleChildScrollView(
                              key: ValueKey(
                                '$_page-$_studentsTab-$_timetable',
                              ),
                              padding:
                                  const EdgeInsets.fromLTRB(
                                80, 20, 80, 40,
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  _breadcrumb(),
                                  const SizedBox(height: 10),
                                  if (_page == 'programs')
                                    _programsPage()
                                  else if (_page == 'year')
                                    _yearPage()
                                  else
                                    _blockPage(),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (_menuOpen)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() {
                            _menuOpen = false;
                          });
                        },
                        child: const SizedBox.expand(),
                      ),
                    ),
                  if (_menuOpen)
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: _menu(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
