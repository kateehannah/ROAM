import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/class_session.dart';
import '../models/reservation.dart';
import '../models/room.dart';
import '../services/auth_service.dart';
import '../services/reservation_service.dart';
import '../services/room_service.dart';
import '../services/supabase_config.dart';
import 'admin_approvals_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_navigation.dart';
import 'admin_examination_screen.dart';
import 'admin_selectors.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() =>
      _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  static const primary = Color(0xFF2E6E8E);
  static const darkBlue = Color(0xFF1B4B66);
  static const header = Color(0xFF3D6983);
  static const accent = Color(0xFF488AA9);
  static const border = Color(0xFF5B8DAB);

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  bool _menuOpen = false;
  bool _loading = false;
  List<Reservation> _reservations = const [];
  List<Room> _rooms = const [];
  List<ClassSession> _schedules = const [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    if (!SupabaseConfig.isInitialized ||
        AuthService.instance.currentUser == null) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        ReservationService.instance.getAllReservations(),
        RoomService.instance.getRooms(activeOnly: false),
        RoomService.instance.getAllSchedules(),
      ]);

      final reservations = results[0] as List<Reservation>;
      final rooms = results[1] as List<Room>;
      final schedules = results[2] as List<ClassSession>;

      try {
        final profile = await AuthService.instance.getCurrentProfile();
        if (profile != null) {
          AdminAccount.syncFromProfile(profile);
        }
      } catch (_) {}

      final pendingCount =
          reservations.where((r) => r.status == 'pending').length;
      AdminApprovalsScreen.pendingCount = pendingCount;

      if (!mounted) return;
      setState(() {
        _reservations = reservations;
        _rooms = rooms;
        _schedules = schedules;
      });
    } catch (_) {
      // Preserve loaded snapshot if background refresh fails.
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String _shortDate(DateTime date) =>
      '${_months[date.month - 1]} ${date.day}';

  TextStyle _style(
    double size, {
    Color color = darkBlue,
    FontWeight weight = FontWeight.w400,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      color: color,
      fontWeight: weight,
    );
  }

  // FEATURE NAVIGATION

  Future<void> _openFeature(String feature) async {
    await AdminNavigation.open(context, feature);

    if (mounted && AuthService.instance.currentUser != null) {
      setState(() {});
      await _loadDashboard();
    }
  }



  // SECTION TITLE
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: _style(
          14,
          weight: FontWeight.w700,
        ),
      ),
    );
  }

  // REUSABLE PANEL
  Widget _panel({
    required Widget child,
    Color color = Colors.white,
    double padding = 18,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: border,
          width: 1.5,
        ),
      ),
      child: child,
    );
  }

  // DASHBOARD ACTION BUTTONS
  Widget _actionButton(
    String title, {
    bool filled = false,
  }) {
    return ElevatedButton(
      onPressed: () => _openFeature(title),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            filled ? darkBlue : Colors.white,
        foregroundColor:
            filled ? Colors.white : darkBlue,
        elevation: 0,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 10,
        ),
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: Text(
        title,
        style: _style(
          13,
          color: filled ? Colors.white : darkBlue,
        ),
      ),
    );
  }

  // STATISTICS CARDS
  Widget _statCard(
    String number,
    String title,
    String subtitle,
  ) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: border,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openFeature(title),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      number,
                      style: _style(
                        30,
                        weight: FontWeight.w700,
                      ).copyWith(height: 1.1),
                    ),
                    Text(
                      title,
                      style: _style(
                        12,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: _style(
                        11,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward,
                color: border,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ROOM APPROVAL CARD
  Widget _approvalCard(
    String title,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _openFeature('Room approval'),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: _style(
                          14,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: _style(
                          12,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward,
                  color: accent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ROOM APPROVALS SECTION

  Widget _approvalSection() {
    final pending = _reservations
        .where((request) => request.status == 'pending')
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('ROOM APPROVALS TO REVIEW'),
        _panel(
          color: primary,
          padding: 15,
          child: Column(
            children: [
              if (pending.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Text(
                      'No pending room approvals',
                      style: _style(
                        14,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              else
                for (final request in pending.take(3))
                  _approvalCard(
                    '${request.roomCode ?? 'Room'} · '
                    '${request.requesterName ?? 'Requester'}',
                    '${_shortDate(request.reservationDate)} · '
                    '${formatMinuteRange(request.startMinute, request.endMinute)} · '
                    '${request.purpose} · ${request.participants} pax',
                  ),
            ],
          ),
        ),
      ],
    );
  }


  // TODAY AT A GLANCE CARD
  Widget _glanceCard(
    String number,
    String label,
  ) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: _style(
              30,
              weight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: _style(
              12,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  // STATUS BADGES
  Widget _status(
    String label, {
    Color background = const Color(0xFFD9E9F0),
    Color textColor = darkBlue,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: _style(
          10,
          color: textColor,
        ),
      ),
    );
  }

  // OPEN REPORTS
  

  Widget _glanceSection() {
    final activeRooms = _rooms.where((r) => r.isActive).length;
    final todayDay = DateTime.now().weekday - 1;
    final classesToday =
        _schedules.where((s) => s.dayOfWeek == todayDay).length;
    final pendingRequests =
        _reservations.where((r) => r.status == 'pending').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('TODAY AT A GLANCE'),
        Row(
          children: [
            Expanded(
              child: _glanceCard(
                '$activeRooms of ${_rooms.length}',
                'Active facilities',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _glanceCard(
                '$classesToday',
                'Classes today',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _glanceCard(
                '$pendingRequests',
                'Pending requests',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Based on recorded schedules, not live sensors.',
          style: _style(
            11,
            color: accent,
          ),
        ),
        const SizedBox(height: 20),
        _sectionTitle('OPEN REPORTS'),
        _panel(
          
child: Column(
  children: [
    for (final report in AdminReportsScreen.reports
        .where((r) => r.status != 'Resolved')
        .take(2)) ...[
      InkWell(
        onTap: () => _openFeature('Open reports'),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 10,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${report.concern} · ${report.room}',
                  style: _style(12),
                ),
              ),
              _status(
                report.status,
                background: report.status == 'In Progress'
                    ? const Color(0xFFFFEEC6)
                    : const Color(0xFFD9E9F0),
              ),
            ],
          ),
        ),
      ),
      const Divider(
        height: 1,
        color: Color(0xFFD9E9F0),
      ),
    ],

    if (AdminReportsScreen.openCount == 0)
      Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'No open reports',
          style: _style(14),
        ),
      ),

    Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => _openFeature('Open reports'),
        child: Text(
          'View all reports (${AdminReportsScreen.openCount})',
          style: _style(12, color: accent),
        ),
      ),
    ),
  ],
),

        ),
      ],
    );
  }

  // EXAMINATION TABLE
  Widget _tableText(
    String text, {
    bool heading = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 7,
        vertical: heading ? 12 : 18,
      ),
      child: Text(
        text,
        style: _style(
          11,
          weight: heading
              ? FontWeight.w700
              : FontWeight.w400,
        ),
      ),
    );
  }

  TableRow _examRow(
    String subject,
    String date,
    String room,
    String proctor,
  ) {
    return TableRow(
      children: [
        _tableText(subject),
        _tableText(date),
        _tableText(room),
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 5,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: _status(
              proctor,
              background: proctor == 'Set'
                  ? const Color(0xFFDAF0E2)
                  : const Color(0xFFFFEEC6),
              textColor: proctor == 'Set'
                  ? const Color(0xFF256A45)
                  : const Color(0xFF805A13),
            ),
          ),
        ),
      ],
    );
  }

  
Widget _examsPanel() {
  // Fixed demonstration week from the Figma.
  final weekStart = DateTime(2026, 12, 7);
  final weekEnd = weekStart.add(
    const Duration(days: 7),
  );

  final exams = AdminExaminationScreen.examRecords
      .where(
        (exam) =>
            !exam.date.isBefore(weekStart) &&
            exam.date.isBefore(weekEnd),
      )
      .toList();

  exams.sort((a, b) {
    final dateOrder = a.date.compareTo(b.date);

    return dateOrder == 0
        ? a.start.compareTo(b.start)
        : dateOrder;
  });

  if (exams.isEmpty) {
    return _panel(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No exams scheduled this week',
              textAlign: TextAlign.center,
              style: _style(
                14,
                weight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add an exam schedule for a block.',
              textAlign: TextAlign.center,
              style: _style(12, color: accent),
            ),
            const SizedBox(height: 14),
            _actionButton(
              'Add exam schedule',
              filled: true,
            ),
          ],
        ),
      ),
    );
  }

  const days = [
    'Mon', 'Tue', 'Wed', 'Thu',
    'Fri', 'Sat', 'Sun',
  ];

  return _panel(
    padding: 0,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(1.6),
          1: FlexColumnWidth(),
          2: FlexColumnWidth(),
          3: FlexColumnWidth(1.2),
        },
        defaultVerticalAlignment:
            TableCellVerticalAlignment.middle,
        border: const TableBorder(
          horizontalInside: BorderSide(
            color: Color(0xFFD9E9F0),
          ),
        ),
        children: [
          TableRow(
            decoration: const BoxDecoration(
              color: Color(0xFFD9E9F0),
            ),
            children: [
              _tableText('Subject', heading: true),
              _tableText('Date', heading: true),
              _tableText('Room', heading: true),
              _tableText('Proctor', heading: true),
            ],
          ),
          for (final exam in exams.take(3))
            _examRow(
              exam.subject.replaceAll(
                'Application Development',
                'App Dev',
              ),
              '${days[exam.date.weekday - 1]} '
              '${AdminSelectors.formatTime(exam.start)}',
              exam.room,
              exam.proctor == 'Not assigned'
                  ? 'No proctor'
                  : 'Set',
            ),
        ],
      ),
    ),
  );
}


  // ROOM UTILIZATION
  Widget _utilizationRow(
    String room,
    double percent,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              room,
              style: _style(12),
            ),
          ),
          Expanded(
            flex: 3,
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 10,
              borderRadius: BorderRadius.circular(20),
              backgroundColor: const Color(0xFFD9E9F0),
              valueColor: const AlwaysStoppedAnimation(
                border,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '${(percent * 100).round()}%',
              textAlign: TextAlign.end,
              style: _style(11),
            ),
          ),
        ],
      ),
    );
  }

  // COLLEGE SNAPSHOT AND RECENT ACTIVITY
  Widget _infoRow(
    String title,
    String value,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: _style(12),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                value,
                style: _style(12),
              ),
            ],
          ),
        ),
        const Divider(
          height: 1,
          color: Color(0xFFD9E9F0),
        ),
      ],
    );
  }

  Widget _bottomSection(
    String title,
    Widget panel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(title),
        Expanded(child: panel),
      ],
    );
  }

  // ADMIN HAMBURGER MENU
  Widget _buildAdminMenu() {
    final items = [
      'Home',
      'College',
      'Examination',
      'Approvals',
      'Reports',
      'Profile',
    ];

    return Container(
      width: 400,
      color: const Color(0xFF4385A0),
      padding: const EdgeInsets.fromLTRB(
        28,
        36,
        28,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              children: items.map((item) {
                final selected = item == 'Home';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: selected
                        ? const Color(0xFF92BBCD)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(40),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _menuOpen = false;
                        });

                        if (item != 'Home') {
                          _openFeature(item);
                        }
                      },
                      child: Container(
                        height: 63,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item,
                                style: _style(
                                  24,
                                  weight: FontWeight.w700,
                                  color: selected
                                      ? darkBlue
                                      : Colors.white,
                                ),
                              ),
                            ),
                            if (item == 'Approvals')
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFFFEEC6,
                                  ),
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${AdminApprovalsScreen.pendingCount}',
                                  style: _style(
                                    11,
                                    color: const Color(
                                      0xFF6B4500,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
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
          const SizedBox(height: 3),
          Text(
            'Administrator · ${AdminAccount.email}',
            style: _style(
              13,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () {
              setState(() {
                _menuOpen = false;
              });

              _openFeature('Sign out');
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'Sign out',
                style: _style(
                  13,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // MAIN DASHBOARD
  Widget _dashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 44,
        vertical: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // GREETING
          Text(
            'Good day,',
            style: _style(
              38,
              color: border,
              weight: FontWeight.w700,
            ).copyWith(height: 1.1),
          ),
          Text(
            'Ms. ${AdminAccount.name}!',
            style: _style(
              56,
              weight: FontWeight.w700,
            ).copyWith(height: 1.2),
          ),

          // ADMINISTRATOR LABEL AND QUICK ACTIONS
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: header,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  'Administrator',
                  style: _style(
                    13,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    _actionButton(
                      'Add exam schedule',
                      filled: true,
                    ),
                    _actionButton('Add block schedule'),
                    _actionButton('Manage rooms'),
                    _actionButton('Review approvals'),
                  ],
                ),
              ),
            ],
          ),
          if (_loading) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(color: primary),
          ],

          const SizedBox(height: 16),

          // STATISTICS
          Row(
            children: [
              Expanded(
                child: _statCard(
  '${AdminApprovalsScreen.pendingCount}',
  'Pending approvals',
  'Awaiting review',
),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _statCard(
  '${AdminReportsScreen.openCount}',
  'Open reports',
  'Awaiting resolution',
),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _statCard(
  '${AdminExaminationScreen.missingProctorCount}',
  'Exams no proctor',
  'This week',
),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _statCard(
                  '1',
                  'Wrong block',
                  'Schedule hidden',
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _statCard(
                  '1',
                  'Block no schedule',
                  'CS 3104',
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ROOM APPROVALS AND TODAY AT A GLANCE
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 60,
                child: _approvalSection(),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 40,
                child: _glanceSection(),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // BOTTOM DASHBOARD PANELS
          SizedBox(
            height: 280,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 30,
                  child: _bottomSection(
                    'EXAMS THIS WEEK',
                    _examsPanel(),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 20,
                  child: _bottomSection(
                    'ROOM UTILIZATION',
                    _panel(
                      child: Column(
                        children: [
                          _utilizationRow('CICS 401', 0.85),
                          _utilizationRow('LAB 2', 0.70),
                          _utilizationRow('CICS 305', 0.55),
                          _utilizationRow('LAB 1', 0.40),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 20,
                  child: _bottomSection(
                    'COLLEGE SNAPSHOT',
                    _panel(
                      child: Column(
                        children: [
                          _infoRow('CS students', '392'),
                          _infoRow('IT students', '468'),
                          _infoRow(
                            'Blocks with no schedule',
                            '1',
                          ),
                          _infoRow(
                            'Wrong block entries',
                            '1',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 22,
                  child: _bottomSection(
                    'RECENT ACTIVITY',
                    _panel(
                      child: Builder(
                        builder: (context) {
                          final recent = _reservations
                              .where((r) => r.status != 'pending')
                              .take(4)
                              .toList();
                          if (recent.isEmpty) {
                            return Center(
                              child: Text(
                                'No recent decisions yet',
                                style: _style(12, color: accent),
                              ),
                            );
                          }
                          return Column(
                            children: [
                              for (final item in recent)
                                _infoRow(
                                  '${item.statusLabel} '
                                  '${item.roomCode ?? 'Room'}',
                                  _shortDate(
                                    item.decidedAt ?? item.reservationDate,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // SCREEN LAYOUT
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
              Color(0xFFEAF6FC),
              Color(0xFFA5D5E1),
            ],
          ),
        ),
        child: Column(
          children: [
            // FIXED HEADER
            Container(
              height: 88,
              color: header,
              padding: const EdgeInsets.symmetric(
                horizontal: 44,
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/roam_logo_white_header.png',
                    width: 145,
                    height: 48,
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
                      size: 32,
                      color: Color(0xFFD9E9F0),
                    ),
                  ),
                ],
              ),
            ),

            // FULL-WIDTH SCROLLABLE DASHBOARD
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: constraints.maxWidth < 1150
                                ? 1150
                                : constraints.maxWidth,
                            child: _dashboard(),
                          ),
                        );
                      },
                    ),
                  ),

                  // CLOSE MENU WHEN CLICKING OUTSIDE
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

                  // RIGHT-SIDE ADMIN MENU
                  if (_menuOpen)
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      child: _buildAdminMenu(),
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
