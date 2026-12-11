import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/class_session.dart';
import '../models/room.dart';
<<<<<<< HEAD
import '../services/roster_service.dart';
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
import '../services/room_service.dart';
import '../services/supabase_config.dart';
import 'admin_profile_screen.dart';
import 'admin_approvals_screen.dart';
import 'admin_selectors.dart';

<<<<<<< HEAD
=======
class AdminStudent {
  String name;
  String id;
  String block;

  AdminStudent(this.name, this.id, this.block);
}

>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
    'Sunday',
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

<<<<<<< HEAD
=======
  final studentCounts = [
    [105, 98, 96, 93],
    [120, 118, 117, 113],
  ];

>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  final conflictCounts = [
    [0, 0, 2, 0],
    [0, 0, 1, 0],
  ];

<<<<<<< HEAD
  List<RosterStudent> _roster = const [];
=======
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

>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  List<Room> _dbRooms = const [];
  List<ClassSession> _dbSchedules = const [];
  bool _loading = false;
  String? _loadError;

  String _page = 'programs';
  int _program = 0;
  int _year = 3;
  String _block = 'CS 3103';

  bool _studentsTab = false;
  bool _timetable = false;
  bool _menuOpen = false;

  String _search = '';
  String _roomSearch = '';
  String _studentFilter = 'All students';

  final _timeScroll = ScrollController();

  List<ClassSession> get _sessions => _dbSchedules
      .where((s) => s.block.trim().toLowerCase() == _block.trim().toLowerCase())
      .toList();

  List<String> get _availableRoomCodes => _dbRooms.isNotEmpty
      ? _dbRooms.where((r) => r.isActive).map((r) => r.code).toList()
      : rooms;

<<<<<<< HEAD
  List<RosterStudent> get _students => _roster
      .where(
        (s) => s.block.trim().toLowerCase() == _block.trim().toLowerCase(),
      )
      .toList();

  int _rosterCount(int programIndex, int year) => _roster
      .where((s) => s.program == programs[programIndex] && s.yearLevel == year)
      .length;

  int _blockCount(String block) => _roster
      .where((s) => s.block.trim().toLowerCase() == block.trim().toLowerCase())
      .length;

  /// Every block code the admin can assign a student to.
  List<String> get _allBlockCodes {
    final codes = <String>[];
    for (var p = 0; p < programs.length; p++) {
      final prefix = p == 0 ? 'CS' : 'IT';
      for (var y = 1; y <= 4; y++) {
        for (var i = 1; i <= blockCounts[p][y - 1]; i++) {
          codes.add('$prefix ${y}10$i');
        }
      }
    }
    return codes;
  }

  String _programForBlock(String block) =>
      block.trim().toUpperCase().startsWith('IT') ? programs[1] : programs[0];

  int _yearForBlock(String block) {
    final digits = RegExp(r'\d').firstMatch(block)?.group(0);
    return int.tryParse(digits ?? '') ?? 1;
  }
=======
  List<AdminStudent> get _students =>
      studentRecords.putIfAbsent(_block, () => []);
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

  String get _yearLabel =>
      ['1st', '2nd', '3rd', '4th'][_year - 1];

  @override
  void initState() {
    super.initState();

    if (widget.initialPage == 'rooms') {
      _page = 'rooms';
    } else if (widget.initialPage != 'programs') {
      _page = 'block';

      if (widget.initialPage == 'missing') {
        _block = 'CS 3104';
      }

      if (widget.initialPage == 'wrong') {
        _studentsTab = true;
<<<<<<< HEAD
=======
        _studentFilter = 'Wrong Block';
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      }
    }

    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    await _loadData();
    if (widget.initialPage == 'add' && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _editSchedule();
      });
    }
  }

  Future<void> _loadData() async {
    if (!SupabaseConfig.isInitialized) return;

    setState(() {
      _loading = true;
      _loadError = null;
    });

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        RoomService.instance.getRooms(activeOnly: false),
        RoomService.instance.getAllSchedules(),
<<<<<<< HEAD
        // If migration 004 has not been run yet, keep the rest of the page working.
        RosterService.instance
            .getAll()
            .catchError((_) => <RosterStudent>[]),
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      ]);

      final loadedRooms = results[0] as List<Room>;
      final loadedSchedules = results[1] as List<ClassSession>;
<<<<<<< HEAD
      final loadedRoster = results[2] as List<RosterStudent>;
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

      if (!mounted) return;
      setState(() {
        _dbRooms = loadedRooms;
        _dbSchedules = loadedSchedules;
<<<<<<< HEAD
        _roster = loadedRoster;
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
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
    bool danger = false,
  }) {
    final buttonColor = danger ? red : dark;
    return ElevatedButton(
      onPressed: action,
      style: ElevatedButton.styleFrom(
        backgroundColor: filled ? buttonColor : Colors.white,
        foregroundColor: filled ? Colors.white : buttonColor,
        disabledBackgroundColor: const Color(0xFFD5E6EE),
        disabledForegroundColor: muted,
        elevation: 0,
        minimumSize: const Size(90, 40),
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 10,
        ),
        side: BorderSide(color: danger ? red : border),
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
        if (_page == 'rooms') ...[
          Text('/', style: _style(16, color: muted)),
          Text(
            'Manage Rooms',
            style: _style(
              16,
              weight: FontWeight.w600,
            ),
          ),
        ],
        if (_page != 'programs' && _page != 'rooms') ...[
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

<<<<<<< HEAD
    final totalStudents = List.generate(
      4,
      (i) => _rosterCount(index, i + 1),
    ).reduce((a, b) => a + b);
=======
    final totalStudents = studentCounts[index]
        .reduce((a, b) => a + b);
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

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
<<<<<<< HEAD
                _cell('${_rosterCount(index, i + 1)}'),
=======
                _cell('${studentCounts[index][i]}'),
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
        Row(
          children: [
            Expanded(
              child: Text(
                'College Programs',
                style: _style(
                  72,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            _button('Manage Rooms', () {
              setState(() {
                _page = 'rooms';
              });
            }),
          ],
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
<<<<<<< HEAD
    final total = _rosterCount(_program, _year);
=======
    final total = studentCounts[_program][_year - 1];
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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

<<<<<<< HEAD
                  final students = _blockCount(code);
=======
                  final students = total ~/ count +
                      (i < total % count ? 1 : 0);
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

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
                final roomLabel = session.roomCode ?? 'Room';
                return [
                  _cell(session.subject),
                  _cell(session.instructor),
                  _cell(days[session.dayOfWeek].substring(0, 3)),
                  _cell(_range(session.startMinute, session.endMinute)),
                  _cell(roomLabel),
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
            ' subjects · Scheduling hours: 7:00 AM–7:00 PM',
            style: _style(14, color: muted),
          ),
        ],
      ),
    );
  }

  // WEEKLY TIMETABLE VIEW
  Widget _weeklyTimetable() {
    const hourHeight = 57.0;
    const dayStart = 420;
    const hourCount = 12;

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
                '7:00 AM–7:00 PM',
                style: _style(13, color: muted),
              ),
              const SizedBox(width: 12),
              _button('Start at 7 AM', () {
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
                      for (final day in days.take(6))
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
                      height: hourHeight * hourCount,
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 80,
                            child: Column(
                              children: List.generate(
                                hourCount,
                                (i) => Container(
                                  height: hourHeight,
                                  alignment:
                                      Alignment.topLeft,
                                  padding:
                                      const EdgeInsets.all(8),
                                  child: Text(
                                    _time((i + 7) * 60)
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
                                      hourCount * 2,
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
                                        (s) => s.dayOfWeek == day,
                                      ))
                                    Positioned(
                                      left: 3,
                                      right: 3,
                                      top: ((session.startMinute - dayStart) /
                                              60 *
                                              hourHeight)
                                          .clamp(0.0, hourHeight * hourCount),
                                      height: ((session.endMinute -
                                                  session.startMinute) /
                                              60 *
                                              hourHeight)
                                          .clamp(24.0, hourHeight * hourCount),
                                      child: Material(
                                        color: const Color(0xFFF4F9FC),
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
                                                '${_range(session.startMinute, session.endMinute)}'
                                                ' · ${session.roomCode ?? 'Room'}',
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets
                                                      .all(4),
                                              child: Text(
                                                '${session.subject}\n'
                                                '${session.instructor}\n'
                                                '${_range(session.startMinute, session.endMinute)}'
                                                ' · ${session.roomCode ?? 'Room'}',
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
    ClassSession? original,
  ]) async {
    final subjectController = TextEditingController(
      text: original?.subject ?? '',
    );
    final instructorController = TextEditingController(
      text: original?.instructor ?? '',
    );

    final roomChoices = <String>{
      ..._availableRoomCodes,
      if (original?.roomCode != null && original!.roomCode!.isNotEmpty)
        original.roomCode!,
    }.toList();

    String room = original?.roomCode ??
        (roomChoices.isNotEmpty ? roomChoices.first : 'CICS 401');

    int day = original?.dayOfWeek ?? 0;
    int start = original?.startMinute ?? 480;
    int end = original?.endMinute ?? 570;

    final dayChoices = List.generate(
      original?.dayOfWeek == 6 ? 7 : 6,
      (i) => i,
    );

    String? error;
    bool saving = false;

    final times = List.generate(
      25,
      (i) => 420 + i * 30,
    );

    String? checkConflict() {
      if (start >= end) {
        return 'End time must be later than start time.';
      }

      if (start < 420 || end > 1140) {
        return 'Scheduling hours: 7:00 AM–7:00 PM.';
      }

      final instructorText = instructorController.text.trim().toLowerCase();
      final targetBlock = (original?.block ?? _block).trim().toLowerCase();

      for (final session in _dbSchedules) {
        if (original != null && session.id == original.id) continue;

        final overlaps = session.dayOfWeek == day &&
            start < session.endMinute &&
            end > session.startMinute;

        if (!overlaps) continue;

        if (session.roomCode == room) {
          return '$room is occupied by ${session.block} '
              'from ${_time(session.startMinute)} '
              'to ${_time(session.endMinute)}. '
              'Choose another room or time.';
        }

        if (instructorText.isNotEmpty &&
            session.instructor.trim().toLowerCase() == instructorText) {
          return '${session.instructor} already has a class '
              'during this time.';
        }

        if (session.block.trim().toLowerCase() == targetBlock) {
          return '${original?.block ?? _block} already has a class '
              'during this time.';
        }
      }

      return null;
    }

    try {
      await showDialog<void>(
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
                        Text('Subject', style: _style(14)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: subjectController,
                          style: _style(14),
                          decoration: _inputDecoration(
                            hint: 'e.g. IT 331 – Application Development',
                          ),
                          onChanged: (_) => change(() {}),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Instructor', style: _style(14)),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: instructorController,
                                    style: _style(14),
                                    decoration: _inputDecoration(
                                      hint: 'e.g. Mr. Manalo',
                                    ),
                                    onChanged: (_) => change(() {}),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 22),
                                child: _dropdown<String>(
                                  'Room',
                                  room,
                                  roomChoices,
                                  (v) => change(() => room = v),
                                  invalid: error != null,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _dropdown<int>(
                                'Day',
                                day,
                                dayChoices,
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
                                '7:00 AM–7:00 PM.',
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
                            if (original != null) ...[
                              _button(
                                'Delete',
                                saving
                                    ? null
                                    : () async {
                                        if (!SupabaseConfig.isInitialized) {
                                          update(() {
                                            error = 'Supabase is not configured.';
                                          });
                                          return;
                                        }
                                        update(() {
                                          saving = true;
                                          error = null;
                                        });
                                        try {
                                          await RoomService.instance
                                              .deleteClassSchedule(original.id);
                                          await _loadData();
                                          if (!dialogContext.mounted) return;
                                          Navigator.pop(dialogContext);
                                          if (mounted) {
                                            _message('Schedule deleted.');
                                          }
                                        } on PostgrestException catch (e) {
                                          update(() {
                                            error = e.message;
                                            saving = false;
                                          });
                                        } catch (e) {
                                          update(() {
                                            error = e.toString();
                                            saving = false;
                                          });
                                        }
                                      },
                                filled: false,
                                danger: true,
                              ),
                              const Spacer(),
                            ],
                            _button(
                              'Cancel',
                              saving
                                  ? null
                                  : () => Navigator.pop(dialogContext),
                              filled: false,
                            ),
                            const SizedBox(width: 12),
                            _button(
                              saving ? 'Saving...' : 'Save Schedule',
                              saving
                                  ? null
                                  : () async {
                                      final cleanSubject =
                                          subjectController.text.trim();
                                      final cleanInstructor =
                                          instructorController.text.trim();
                                      if (cleanSubject.isEmpty) {
                                        update(() {
                                          error = 'Subject is required.';
                                        });
                                        return;
                                      }
                                      if (cleanInstructor.isEmpty) {
                                        update(() {
                                          error = 'Instructor is required.';
                                        });
                                        return;
                                      }

                                      final conflict = checkConflict();
                                      if (conflict != null) {
                                        update(() {
                                          error = conflict;
                                        });
                                        return;
                                      }

                                      if (!SupabaseConfig.isInitialized) {
                                        update(() {
                                          error = 'Supabase is not configured.';
                                        });
                                        return;
                                      }

                                      final matchedRooms = _dbRooms.where(
                                        (r) => r.code == room,
                                      );
                                      if (matchedRooms.isEmpty) {
                                        update(() {
                                          error =
                                              'Selected room was not found in the database.';
                                        });
                                        return;
                                      }
                                      final targetRoom = matchedRooms.first;

                                      update(() {
                                        saving = true;
                                        error = null;
                                      });

                                      try {
                                        final payload = ClassSession(
                                          id: original?.id ?? '',
                                          roomId: targetRoom.id,
                                          roomCode: targetRoom.code,
                                          subject: cleanSubject,
                                          instructor: cleanInstructor,
                                          block: original?.block ?? _block,
                                          dayOfWeek: day,
                                          startMinute: start,
                                          endMinute: end,
                                        );

                                        if (original == null) {
                                          await RoomService.instance
                                              .createClassSchedule(payload);
                                        } else {
                                          await RoomService.instance
                                              .updateClassSchedule(payload);
                                        }

                                        await _loadData();
                                        if (!dialogContext.mounted) return;
                                        Navigator.pop(dialogContext);
                                        if (mounted) {
                                          _message('Schedule saved.');
                                        }
                                      } on PostgrestException catch (e) {
                                        update(() {
                                          error = e.message;
                                          saving = false;
                                        });
                                      } catch (e) {
                                        update(() {
                                          error = e.toString();
                                          saving = false;
                                        });
                                      }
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
    } finally {
      subjectController.dispose();
      instructorController.dispose();
    }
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
<<<<<<< HEAD
    final all = _students;
    final registered = all.where((student) => student.isRegistered).length;

    final filtered = all.where((student) {
      final query = _search.trim().toLowerCase();
      final matchesSearch = query.isEmpty ||
          student.fullName.toLowerCase().contains(query) ||
          student.srCode.toLowerCase().contains(query);

      final matchesStatus = _studentFilter == 'All students' ||
          (_studentFilter == 'Registered' && student.isRegistered) ||
          (_studentFilter == 'Not registered' && !student.isRegistered);
=======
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
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

      return matchesSearch && matchesStatus;
    }).toList();

    return Column(
      children: [
        _summaryRow([
<<<<<<< HEAD
          ['${all.length}', 'Enrolled students'],
          ['$registered', 'With ROAM account'],
          ['${all.length - registered}', 'Not registered yet'],
=======
          ['$total', 'Total students'],
          ['${total - wrong}', 'Enrolled students'],
          ['$wrong', 'Incorrect block assignments'],
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
<<<<<<< HEAD
                  hint: 'Search by student name or SR-code',
=======
                  hint: 'Search by student name or ID',
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
<<<<<<< HEAD
                ['All students', 'Registered', 'Not registered'],
=======
                ['All students', 'Enrolled', 'Wrong Block'],
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
<<<<<<< HEAD
                  'SR-code',
                  'Block',
                  'Account',
                  'Action',
                ],
                filtered.map((student) {
                  return [
                    _cell(student.fullName, bold: true),
                    _cell(student.srCode),
                    _cell(student.block),
                    _badge(
                      student.isRegistered ? 'Registered' : 'Not registered',
                      conflict: !student.isRegistered,
                    ),
                    _button(
                      'Edit',
                      () => _editStudent(student),
                    ),
=======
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
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
                  ];
                }).toList(),
                rowHeight: 48,
                widths: const {
                  0: FlexColumnWidth(2),
                  1: FlexColumnWidth(1.4),
<<<<<<< HEAD
                  2: FlexColumnWidth(1.2),
=======
                  2: FlexColumnWidth(1.3),
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
<<<<<<< HEAD
                'Showing ${filtered.length} of ${all.length} students',
=======
                'Showing ${filtered.length} of $total students',
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
                style: _style(14, color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

<<<<<<< HEAD
  String _friendlyError(Object error) {
    final text = error.toString();
    if (text.contains('duplicate key') || text.contains('23505')) {
      return 'That SR-code is already in the enrollment list.';
    }
    if (text.contains('student_roster') && text.contains('does not exist')) {
      return 'Run migration 004 in Supabase first.';
    }
    return text.replaceFirst('Exception: ', '');
  }

  // EDIT / MOVE / REMOVE STUDENT (admin assigns the block)
  void _editStudent(RosterStudent student) {
    var name = student.fullName;
    var code = student.srCode;
    var block = student.block;
    String? error;
    var saving = false;

    final blocks = {..._allBlockCodes, block}.toList();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, update) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                'Edit student',
                style: _style(26, weight: FontWeight.w700),
              ),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Full name', style: _style(14)),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: name,
                        decoration: _inputDecoration(),
                        onChanged: (value) => name = value,
                      ),
                      const SizedBox(height: 16),
                      Text('SR-code', style: _style(14)),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: code,
                        decoration: _inputDecoration(),
                        onChanged: (value) => code = value,
                      ),
                      const SizedBox(height: 16),
                      Text('Assigned block', style: _style(14)),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: block,
                        isExpanded: true,
                        decoration: _inputDecoration(),
                        items: blocks
                            .map(
                              (b) => DropdownMenuItem<String>(
                                value: b,
                                child: Text(b),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) update(() => block = value);
                        },
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 10),
                        Text(error!, style: _style(12, color: red)),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                _button(
                  'Remove',
                  saving
                      ? null
                      : () async {
                          final confirmed = await _confirmRemove(student);
                          if (!confirmed) return;
                          try {
                            await RosterService.instance.delete(student.id);
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                            await _loadData();
                            _message('Student removed from the enrollment list.');
                          } catch (e) {
                            update(() => error = _friendlyError(e));
                          }
                        },
                  filled: false,
                  danger: true,
                ),
                _button(
                  'Cancel',
                  () => Navigator.pop(dialogContext),
                  filled: false,
                ),
                _button(
                  'Save',
                  saving
                      ? null
                      : () async {
                          if (name.trim().isEmpty || code.trim().isEmpty) {
                            update(() => error = 'Please complete all fields.');
                            return;
                          }
                          update(() {
                            saving = true;
                            error = null;
                          });
                          try {
                            await RosterService.instance.update(
                              RosterStudent(
                                id: student.id,
                                srCode: code,
                                fullName: name,
                                program: _programForBlock(block),
                                yearLevel: _yearForBlock(block),
                                block: block,
                              ),
                            );
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                            await _loadData();
                            _message('Student updated.');
                          } catch (e) {
                            update(() {
                              saving = false;
                              error = _friendlyError(e);
                            });
                          }
                        },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<bool> _confirmRemove(RosterStudent student) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(
            'Remove student?',
            style: _style(24, weight: FontWeight.w700),
          ),
          content: Text(
            '${student.fullName} (${student.srCode}) will be removed from the '
            'enrollment list and will no longer see a block or schedule.',
            style: _style(14).copyWith(height: 1.6),
=======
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
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
          ),
          actions: [
            _button(
              'Cancel',
<<<<<<< HEAD
              () => Navigator.pop(dialogContext, false),
              filled: false,
            ),
            _button(
              'Remove',
              () => Navigator.pop(dialogContext, true),
              danger: true,
            ),
=======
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
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
          ],
        );
      },
    );
<<<<<<< HEAD
    return result ?? false;
  }

  // ADD STUDENT (to the current block)
  void _addStudent() {
    var name = '';
    var id = '';
    String? error;
    var saving = false;
=======
  }

  // ADD STUDENT
  void _addStudent() {
    String name = '';
    String id = '';
    String? error;
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, update) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(
                'Add Student',
<<<<<<< HEAD
                style: _style(26, weight: FontWeight.w700),
=======
                style: _style(
                  26,
                  weight: FontWeight.w700,
                ),
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
              ),
              content: SizedBox(
                width: 450,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
<<<<<<< HEAD
                  crossAxisAlignment: CrossAxisAlignment.start,
=======
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
                  children: [
                    Text('Full name', style: _style(14)),
                    const SizedBox(height: 8),
                    TextField(
                      decoration: _inputDecoration(),
                      onChanged: (value) => name = value,
                    ),
                    const SizedBox(height: 16),
<<<<<<< HEAD
                    Text('SR-code', style: _style(14)),
=======
                    Text('Student ID', style: _style(14)),
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
<<<<<<< HEAD
                    const SizedBox(height: 6),
                    Text(
                      'The name must match what the student types when '
                      'they register in ROAM.',
                      style: _style(12, color: muted),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 10),
                      Text(error!, style: _style(12, color: red)),
=======
                    if (error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        error!,
                        style: _style(12, color: red),
                      ),
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
<<<<<<< HEAD
                _button(
                  'Add Student',
                  saving
                      ? null
                      : () async {
                          if (name.trim().isEmpty || id.trim().isEmpty) {
                            update(() => error = 'Please complete all fields.');
                            return;
                          }
                          update(() {
                            saving = true;
                            error = null;
                          });
                          try {
                            await RosterService.instance.create(
                              RosterStudent(
                                id: '',
                                srCode: id,
                                fullName: name,
                                program: _programForBlock(_block),
                                yearLevel: _yearForBlock(_block),
                                block: _block,
                              ),
                            );
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                            await _loadData();
                            _message('Student added to $_block.');
                          } catch (e) {
                            update(() {
                              saving = false;
                              error = _friendlyError(e);
                            });
                          }
                        },
                ),
=======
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
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
                if (_sessions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No class sessions for $_block yet.',
                      style: _style(14, color: muted),
                    ),
                  )
                else
                  for (final session in _sessions)
                    ListTile(
                      title: Text(
                        session.subject,
                        style: _style(14),
                      ),
                      subtitle: Text(
                        '${days[session.dayOfWeek]} · '
                        '${_range(session.startMinute, session.endMinute)}',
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

  // ROOM MANAGEMENT PAGE
  Widget _roomsPage() {
    final q = _roomSearch.trim().toLowerCase();
    final filteredRooms = _dbRooms.where((room) {
      if (q.isEmpty) return true;
      return room.code.toLowerCase().contains(q) ||
          room.roomType.toLowerCase().contains(q) ||
          room.floorLabel.toLowerCase().contains(q) ||
          room.equipment.any((item) => item.toLowerCase().contains(q));
    }).toList();

    final activeCount = _dbRooms.where((r) => r.isActive).length;
    final inactiveCount = _dbRooms.length - activeCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Manage Rooms',
                style: _style(60, weight: FontWeight.w700),
              ),
            ),
            _button(
              'Refresh',
              _loading ? null : _loadData,
              filled: false,
            ),
            const SizedBox(width: 12),
            _button('Add Room', () => _editRoomDialog()),
          ],
        ),
        const SizedBox(height: 20),
        _summaryRow([
          ['${_dbRooms.length}', 'Total Facilities'],
          ['$activeCount', 'Active Rooms'],
          ['$inactiveCount', 'Inactive Rooms'],
        ]),
        const SizedBox(height: 20),
        TextFormField(
          initialValue: _roomSearch,
          style: _style(14),
          decoration: _inputDecoration(
            hint: 'Search by room code, floor, type, or equipment',
            prefix: const Icon(Icons.search, color: muted),
          ),
          onChanged: (value) {
            setState(() {
              _roomSearch = value;
            });
          },
        ),
        const SizedBox(height: 20),
        _panel(
          filteredRooms.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: Text(
                      _dbRooms.isEmpty
                          ? 'No rooms loaded yet.'
                          : 'No rooms match "$_roomSearch".',
                      style: _style(16, color: muted),
                    ),
                  ),
                )
              : _table(
                  [
                    'Code',
                    'Floor',
                    'Type',
                    'Capacity',
                    'Equipment',
                    'Status',
                    'Action',
                  ],
                  filteredRooms.map((room) {
                    return [
                      _cell(room.code, bold: true),
                      _cell(room.floorLabel),
                      _cell(room.roomType),
                      _cell('${room.capacity} seats'),
                      _cell(
                        room.equipment.isEmpty
                            ? '—'
                            : room.equipment.join(', '),
                      ),
                      _badge(
                        room.isActive ? 'Active' : 'Inactive',
                        conflict: !room.isActive,
                      ),
                      _button('Edit', () => _editRoomDialog(room)),
                    ];
                  }).toList(),
                  rowHeight: 82,
                  widths: const {
                    0: FlexColumnWidth(1.2),
                    1: FlexColumnWidth(1.0),
                    2: FlexColumnWidth(1.5),
                    3: FlexColumnWidth(0.9),
                    4: FlexColumnWidth(2.0),
                    5: FlexColumnWidth(1.1),
                    6: FlexColumnWidth(0.9),
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _editRoomDialog([Room? original]) async {
    const allowedRoomTypes = [
      'Lecture Room',
      'Laboratory',
      'Facility',
    ];
    final codeController = TextEditingController(
      text: original?.code ?? '',
    );
    final capacityController = TextEditingController(
      text: original != null ? '${original.capacity}' : '40',
    );
    final equipmentController = TextEditingController(
      text: original?.equipment.join(', ') ?? '',
    );

    int floor = original?.floor ?? 1;
    String roomType = original != null &&
            allowedRoomTypes.contains(original.roomType)
        ? original.roomType
        : allowedRoomTypes.first;
    bool isActive = original?.isActive ?? true;
    bool saving = false;
    String? error;

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, update) {
              return Dialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: primary, width: 2),
                ),
                child: SizedBox(
                  width: 640,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          original == null ? 'Add Room' : 'Edit Room',
                          style: _style(28, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Room Code', style: _style(14)),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: codeController,
                                    style: _style(14),
                                    decoration: _inputDecoration(
                                      hint: 'e.g. CICS 401',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 22),
                                child: _dropdown<int>(
                                  'Floor',
                                  floor,
                                  const [1, 2, 3, 4, 5],
                                  (v) => update(() => floor = v),
                                  display: (v) => 'Floor $v',
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 22),
                                child: _dropdown<String>(
                                  'Room Type',
                                  roomType,
                                  allowedRoomTypes,
                                  (v) => update(() => roomType = v),
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Capacity', style: _style(14)),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: capacityController,
                                    keyboardType: TextInputType.number,
                                    style: _style(14),
                                    decoration: _inputDecoration(hint: '40'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Equipment (comma-separated)',
                          style: _style(14),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: equipmentController,
                          style: _style(14),
                          decoration: _inputDecoration(
                            hint: 'e.g. Projector, AC, Whiteboard, 40 PCs',
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Active for reservations',
                            style: _style(14, weight: FontWeight.w600),
                          ),
                          value: isActive,
                          activeTrackColor: primary,
                          onChanged: (v) => update(() => isActive = v),
                        ),
                        if (error != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFCE7E5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              error!,
                              style: _style(13, color: red),
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (original != null) ...[
                              _button(
                                'Delete',
                                saving
                                    ? null
                                    : () async {
                                        final confirmed =
                                            await showDialog<bool>(
                                          context: dialogContext,
                                          builder: (confirmContext) {
                                            return AlertDialog(
                                              backgroundColor: Colors.white,
                                              title: Text(
                                                'Delete ${original.code}?',
                                                style: _style(
                                                  20,
                                                  weight: FontWeight.w700,
                                                ),
                                              ),
                                              content: Text(
                                                'Deleting this room removes its class schedules. '
                                                'Rooms with existing reservations cannot be deleted—deactivate them instead.',
                                                style: _style(14),
                                              ),
                                              actions: [
                                                _button(
                                                  'Cancel',
                                                  () => Navigator.pop(
                                                    confirmContext,
                                                    false,
                                                  ),
                                                  filled: false,
                                                ),
                                                _button(
                                                  'Delete',
                                                  () => Navigator.pop(
                                                    confirmContext,
                                                    true,
                                                  ),
                                                  danger: true,
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                        if (confirmed != true) return;
                                        if (!SupabaseConfig.isInitialized) {
                                          update(() {
                                            error =
                                                'Supabase is not configured.';
                                          });
                                          return;
                                        }
                                        update(() {
                                          saving = true;
                                          error = null;
                                        });
                                        try {
                                          await RoomService.instance
                                              .deleteRoom(original.id);
                                          await _loadData();
                                          if (!dialogContext.mounted) return;
                                          Navigator.pop(dialogContext);
                                          if (mounted) {
                                            _message('Room deleted.');
                                          }
                                        } on PostgrestException catch (e) {
                                          update(() {
                                            error = e.code == '23503'
                                                ? 'This room has existing reservation records and cannot be deleted. Turn off "Active for reservations" instead.'
                                                : e.message;
                                            saving = false;
                                          });
                                        } catch (e) {
                                          update(() {
                                            error = e.toString();
                                            saving = false;
                                          });
                                        }
                                      },
                                filled: false,
                                danger: true,
                              ),
                              const Spacer(),
                            ],
                            _button(
                              'Cancel',
                              saving
                                  ? null
                                  : () => Navigator.pop(dialogContext),
                              filled: false,
                            ),
                            const SizedBox(width: 12),
                            _button(
                              saving ? 'Saving...' : 'Save Room',
                              saving
                                  ? null
                                  : () async {
                                      final code = codeController.text.trim();
                                      final capacity = int.tryParse(
                                        capacityController.text.trim(),
                                      );
                                      if (code.isEmpty) {
                                        update(() {
                                          error = 'Room code is required.';
                                        });
                                        return;
                                      }
                                      if (capacity == null || capacity <= 0) {
                                        update(() {
                                          error =
                                              'Capacity must be greater than zero.';
                                        });
                                        return;
                                      }
                                      if (!SupabaseConfig.isInitialized) {
                                        update(() {
                                          error = 'Supabase is not configured.';
                                        });
                                        return;
                                      }

                                      final equipment = equipmentController.text
                                          .split(',')
                                          .map((item) => item.trim())
                                          .where((item) => item.isNotEmpty)
                                          .toList();

                                      update(() {
                                        saving = true;
                                        error = null;
                                      });

                                      try {
                                        final room = Room(
                                          id: original?.id ?? '',
                                          code: code,
                                          floor: floor,
                                          capacity: capacity,
                                          roomType: roomType,
                                          equipment: equipment,
                                          isActive: isActive,
                                        );
                                        if (original == null) {
                                          await RoomService.instance
                                              .createRoom(room);
                                        } else {
                                          await RoomService.instance
                                              .updateRoom(room);
                                        }
                                        await _loadData();
                                        if (!dialogContext.mounted) return;
                                        Navigator.pop(dialogContext);
                                        if (mounted) {
                                          _message('Room saved.');
                                        }
                                      } on PostgrestException catch (e) {
                                        update(() {
                                          error = e.message;
                                          saving = false;
                                        });
                                      } catch (e) {
                                        update(() {
                                          error = e.toString();
                                          saving = false;
                                        });
                                      }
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
    } finally {
      codeController.dispose();
      capacityController.dispose();
      equipmentController.dispose();
    }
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
                                  if (_loading) ...[
                                    const SizedBox(height: 8),
                                    const LinearProgressIndicator(
                                      color: primary,
                                    ),
                                  ],
                                  if (_loadError != null) ...[
                                    const SizedBox(height: 12),
                                    _panel(
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _loadError!,
                                              style: _style(
                                                13,
                                                color: red,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          _button(
                                            'Retry',
                                            _loadData,
                                            filled: false,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  if (_page == 'programs')
                                    _programsPage()
                                  else if (_page == 'rooms')
                                    _roomsPage()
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
