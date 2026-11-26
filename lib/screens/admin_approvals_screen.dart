
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_profile_screen.dart';

class AdminDesktopUI {
  static const primary = Color(0xFF2E6E8E);
  static const dark = Color(0xFF1B4B66);
  static const border = Color(0xFF81A9BE);
  static const muted = Color(0xFF57788A);
  static const red = Color(0xFFA13232);

  static TextStyle style(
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

  static Widget button(
    String label,
    VoidCallback? action, {
    bool filled = true,
    bool danger = false,
  }) {
    final color = danger ? red : dark;

    return ElevatedButton(
      onPressed: action,
      style: ElevatedButton.styleFrom(
        backgroundColor:
            filled ? color : Colors.white,
        foregroundColor:
            filled ? Colors.white : color,
        elevation: 0,
        minimumSize: const Size(95, 40),
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 12,
        ),
        side: BorderSide(
          color: danger ? red : border,
        ),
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

  static Widget badge(String status) {
    Color bg = const Color(0xFFE2EFF5);
    Color fg = dark;

    if ([
      'Approved',
      'Booked',
      'Free now',
      'Resolved',
    ].contains(status)) {
      bg = const Color(0xFFDFF3EA);
      fg = const Color(0xFF1B684D);
    }

    if ([
      'Pending',
      'Has issue',
      'In Progress',
    ].contains(status)) {
      bg = const Color(0xFFFFEEC6);
      fg = const Color(0xFF805A13);
    }

    if (status == 'Rejected') {
      bg = const Color(0xFFFCE7E5);
      fg = red;
    }

    return Container(
      constraints: const BoxConstraints(
        minWidth: 96,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        status,
        textAlign: TextAlign.center,
        style: style(12, color: fg),
      ),
    );
  }

  static Widget panel(
    Widget child, {
    double padding = 24,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: border,
          width: 1.3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26000000),
            blurRadius: 5,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  static Widget title(String text) {
    return Text(
      text,
      style: style(
        24,
        color: primary,
        weight: FontWeight.w700,
      ),
    );
  }

  static Widget cell(
    String text, {
    bool bold = false,
  }) {
    return Text(
      text,
      style: style(
        13,
        weight: bold
            ? FontWeight.w600
            : FontWeight.w400,
      ),
    );
  }

  static Widget table(
    List<String> headings,
    List<List<Widget>> rows, {
    required String footer,
    Map<int, TableColumnWidth>? widths,
    double rowHeight = 80,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: border,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Table(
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
                children: headings.map((heading) {
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 18,
                    ),
                    child: Text(
                      heading,
                      style: style(
                        13,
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
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      alignment: Alignment.centerLeft,
                      child: cell,
                    );
                  }).toList(),
                ),
            ],
          ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.all(50),
              child: Text(
                'No records to display.',
                style: style(16, color: muted),
              ),
            ),
          Container(
            width: double.infinity,
            color: const Color(0xFFF4F9FC),
            padding: const EdgeInsets.all(16),
            child: Text(
              footer,
              style: style(13, color: muted),
            ),
          ),
        ],
      ),
    );
  }

  static Widget detailRow(
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: style(14, color: muted),
            ),
          ),
          const SizedBox(width: 20),
          Flexible(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: style(
                14,
                weight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static InputDecoration inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
    );
  }
}

// REUSABLE DESKTOP SCREEN SHELL
class AdminDesktopShell extends StatefulWidget {
  final String section;
  final Widget child;
  final int approvalCount;

  const AdminDesktopShell({
    super.key,
    required this.section,
    required this.child,
    this.approvalCount = 3,
  });

  @override
  State<AdminDesktopShell> createState() =>
      _AdminDesktopShellState();
}

class _AdminDesktopShellState
    extends State<AdminDesktopShell> {
  bool _menuOpen = false;

  Widget _menu() {
    return Container(
      width: 400,
      color: const Color(0xFF4385A0),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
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
                    padding:
                        const EdgeInsets.only(
                      bottom: 8,
                    ),
                    child: Material(
                      color: item == widget.section
                          ? const Color(0xFF92BBCD)
                          : Colors.transparent,
                      borderRadius:
                          BorderRadius.circular(40),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 8,
                        ),
                        title: Text(
                          item,
                          style: AdminDesktopUI.style(
                            24,
                            color:
                                item == widget.section
                                    ? AdminDesktopUI.dark
                                    : Colors.white,
                            weight:
                                FontWeight.w700,
                          ),
                        ),
                        trailing: item == 'Approvals'
                            ? AdminDesktopUI.badge(
                                '${widget.approvalCount}',
                              )
                            : null,
                        onTap: () {
                          setState(() {
                            _menuOpen = false;
                          });

                          if (item == 'Home') {
                            Navigator.pop(context);
                          } else if (
                            item != widget.section
                          ) {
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
            style: AdminDesktopUI.style(
              15,
              color: Colors.white,
              weight: FontWeight.w700,
            ),
          ),
          Text(
            'Administrator · ${AdminAccount.email}',
            style: AdminDesktopUI.style(
              13,
              color: Colors.white,
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, 'Sign out');
            },
            child: Text(
              'Sign out',
              style: AdminDesktopUI.style(
                13,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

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
              color: AdminDesktopUI.primary,
              padding:
                  const EdgeInsets.symmetric(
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
                        return SingleChildScrollView(
                          scrollDirection:
                              Axis.horizontal,
                          child: SizedBox(
                            width:
                                constraints.maxWidth <
                                        1250
                                    ? 1250
                                    : constraints.maxWidth,
                            child: SingleChildScrollView(
                              padding:
                                  const EdgeInsets.fromLTRB(
                                80, 24, 80, 40,
                              ),
                              child: widget.child,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (_menuOpen)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior:
                            HitTestBehavior.opaque,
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
                      top: 0,
                      bottom: 0,
                      right: 0,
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

// APPROVAL DATA MODEL
class AdminRoomRequest {
  final String room;
  final String faculty;
  final String dateTime;
  final String purpose;
  final String note;

  String status;
  String decidedBy;

  AdminRoomRequest(
    this.room,
    this.faculty,
    this.dateTime,
    this.purpose,
    this.note, {
    this.status = 'Pending',
    this.decidedBy = '',
  });
}

class AdminApprovalsScreen extends StatefulWidget {
  final String? selectedRoom;

  const AdminApprovalsScreen({
    super.key,
    this.selectedRoom,
  });

  static final List<AdminRoomRequest> requests = [
    AdminRoomRequest(
      'CICS 305',
      'Mr. Manalo',
      'Dec 8 · 10:00–11:00 AM',
      'Make-up class',
      'Projector needs repair',
    ),
    AdminRoomRequest(
      'LAB 3',
      'Prof. Reyes',
      'Dec 8 · 1:00–3:00 PM',
      'Consultation',
      'No reported issue',
    ),
    AdminRoomRequest(
      'LAB 1',
      'Prof. Cruz',
      'Dec 9 · 9:00–10:00 AM',
      'Meeting',
      'No reported issue',
    ),
    AdminRoomRequest(
      'CICS 401',
      'Mr. Manalo',
      'Dec 7 · 1:00–3:00 PM',
      'Make-up class',
      'Auto-booked, no issue',
      status: 'Booked',
      decidedBy: 'System',
    ),
    AdminRoomRequest(
      'LAB 4',
      'Prof. Cruz',
      'Nov 30 · 2:00–4:00 PM',
      'Class',
      'Issue noted',
      status: 'Approved',
      decidedBy: 'L. Palad',
    ),
    AdminRoomRequest(
      'LAB 1',
      'Prof. Reyes',
      'Nov 25 · 1:00–3:00 PM',
      'Class',
      'Room occupied',
      status: 'Rejected',
      decidedBy: 'L. Palad',
    ),
    AdminRoomRequest(
      'CICS 201',
      'Prof. Lim',
      'Nov 24 · 9:00–10:00 AM',
      'Class',
      'Auto-booked, no issue',
      status: 'Booked',
      decidedBy: 'System',
    ),
    AdminRoomRequest(
      'LAB 2',
      'Mr. Manalo',
      'Nov 23 · 3:00–5:00 PM',
      'Class',
      'Projector issue noted',
      status: 'Approved',
      decidedBy: 'L. Palad',
    ),
    AdminRoomRequest(
      'CICS 305',
      'Prof. Reyes',
      'Nov 20 · 8:00–9:00 AM',
      'Class',
      'Auto-booked, no issue',
      status: 'Booked',
      decidedBy: 'System',
    ),
    AdminRoomRequest(
      'LAB 3',
      'Prof. Cruz',
      'Nov 18 · 1:00–2:00 PM',
      'Class',
      'Time conflict',
      status: 'Rejected',
      decidedBy: 'L. Palad',
    ),
  ];

  static int get pendingCount => requests
      .where((r) => r.status == 'Pending')
      .length;

  @override
  State<AdminApprovalsScreen> createState() =>
      _AdminApprovalsScreenState();
}

class _AdminApprovalsScreenState
    extends State<AdminApprovalsScreen> {
  bool _records = false;
  AdminRoomRequest? _selected;

  List<AdminRoomRequest> get _pending =>
      AdminApprovalsScreen.requests
          .where((r) => r.status == 'Pending')
          .toList();

  List<AdminRoomRequest> get _history =>
      AdminApprovalsScreen.requests
          .where((r) => r.status != 'Pending')
          .toList();

  @override
  void initState() {
    super.initState();

    if (_pending.isNotEmpty) {
      _selected = _pending.firstWhere(
        (r) => r.room == widget.selectedRoom,
        orElse: () => _pending.first,
      );
    }
  }

  void _decide(
    AdminRoomRequest request,
    String result,
  ) {
    if (request.status != 'Pending') return;

    setState(() {
      request.status = result;
      request.decidedBy = 'L. Palad';

      _selected =
          _pending.isEmpty ? null : _pending.first;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Room request ${result.toLowerCase()}. (Demo)',
        ),
        backgroundColor: AdminDesktopUI.primary,
      ),
    );
  }

  void _review(AdminRoomRequest request) {
    setState(() {
      _selected = request;
    });

    showDialog(
      context: context,
      barrierColor: const Color(0x661B4B66),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(
              color: AdminDesktopUI.primary,
              width: 2,
            ),
          ),
          child: SizedBox(
            width: 670,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Review Room Request',
                    style: AdminDesktopUI.style(
                      28,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AdminDesktopUI.detailRow(
                    'Room', request.room,
                  ),
                  AdminDesktopUI.detailRow(
                    'Requested by', request.faculty,
                  ),
                  AdminDesktopUI.detailRow(
                    'Date and Time', request.dateTime,
                  ),
                  AdminDesktopUI.detailRow(
                    'Purpose', request.purpose,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4DA),
                      borderRadius:
                          BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Room note',
                          style: AdminDesktopUI.style(
                            13,
                            color: const Color(0xFF805A13),
                          ),
                        ),
                        Text(
                          request.note,
                          style: AdminDesktopUI.style(
                            15,
                            color: const Color(0xFF805A13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.end,
                    children: [
                      AdminDesktopUI.button(
                        'Close',
                        () => Navigator.pop(
                          dialogContext,
                        ),
                        filled: false,
                      ),
                      const SizedBox(width: 12),
                      AdminDesktopUI.button(
                        'Reject',
                        () {
                          Navigator.pop(dialogContext);
                          _decide(request, 'Rejected');
                        },
                        filled: false,
                        danger: true,
                      ),
                      const SizedBox(width: 12),
                      AdminDesktopUI.button(
                        'Approve',
                        () {
                          Navigator.pop(dialogContext);
                          _decide(request, 'Approved');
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
  }

  Widget _pendingTable() {
    return AdminDesktopUI.table(
      [
        'Room',
        'Requested By',
        'Date and Time',
        'Purpose',
        'Status',
        'Action',
      ],
      _pending.map((request) {
        return [
          AdminDesktopUI.cell(request.room),
          AdminDesktopUI.cell(request.faculty),
          AdminDesktopUI.cell(request.dateTime),
          AdminDesktopUI.cell(request.purpose),
          AdminDesktopUI.badge(request.status),
          AdminDesktopUI.button(
            'Review',
            () => _review(request),
          ),
        ];
      }).toList(),
      footer: 'Faculty requests awaiting review',
      rowHeight: 88,
      widths: const {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(1.3),
        2: FlexColumnWidth(2),
        3: FlexColumnWidth(1.4),
        4: FlexColumnWidth(1.3),
        5: FlexColumnWidth(1.3),
      },
    );
  }

  Widget _smallDetail(
    String label,
    String value,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AdminDesktopUI.style(
            12,
            color: AdminDesktopUI.muted,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: AdminDesktopUI.style(15),
        ),
      ],
    );
  }

  Widget _selectedPanel() {
    final request = _selected;

    if (request == null) {
      return AdminDesktopUI.panel(
        Text(
          'No pending room requests.',
          style: AdminDesktopUI.style(16),
        ),
      );
    }

    return AdminDesktopUI.panel(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          AdminDesktopUI.title('Selected Request'),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    _smallDetail(
                      'Room', request.room,
                    ),
                    const SizedBox(height: 18),
                    _smallDetail(
                      'Requested time',
                      request.dateTime,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    _smallDetail(
                      'Requested by',
                      request.faculty,
                    ),
                    const SizedBox(height: 18),
                    _smallDetail(
                      'Room note',
                      request.note,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.end,
            children: [
              AdminDesktopUI.button(
                'Reject',
                () => _decide(request, 'Rejected'),
                filled: false,
                danger: true,
              ),
              const SizedBox(width: 12),
              AdminDesktopUI.button(
                'Approve',
                () => _decide(request, 'Approved'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roomStatusPanel() {
    const rooms = [
      ['CICS 401', 'Free now'],
      ['LAB 2', 'In use'],
      ['CICS 305', 'Has issue'],
      ['LAB 1', 'In use'],
      ['LAB 3', 'Free now'],
      ['Physics Lab', 'Free now'],
    ];

    return AdminDesktopUI.panel(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          AdminDesktopUI.title('Room Status Now'),
          const SizedBox(height: 18),
          for (final room in rooms) ...[
            Padding(
              padding:
                  const EdgeInsets.symmetric(
                vertical: 8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AdminDesktopUI.cell(
                      room[0],
                    ),
                  ),
                  AdminDesktopUI.badge(room[1]),
                ],
              ),
            ),
            const Divider(
              height: 1,
              color: Color(0xFFDDEAF0),
            ),
          ],
        ],
      ),
    );
  }

  Widget _recordsTable() {
    return AdminDesktopUI.table(
      [
        'Room',
        'Faculty',
        'Date and Time',
        'Note',
        'Result',
        'Decided By',
      ],
      _history.map((request) {
        return [
          AdminDesktopUI.cell(request.room),
          AdminDesktopUI.cell(request.faculty),
          AdminDesktopUI.cell(request.dateTime),
          AdminDesktopUI.cell(request.note),
          AdminDesktopUI.badge(request.status),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              AdminDesktopUI.cell(
                request.decidedBy,
              ),
              Text(
                request.decidedBy == 'System'
                    ? 'Automatic'
                    : 'Administrator',
                style: AdminDesktopUI.style(
                  11,
                  color: AdminDesktopUI.muted,
                ),
              ),
            ],
          ),
        ];
      }).toList(),
      footer:
          '${_history.length} historical records · '
          'System entries are processed automatically',
      widths: const {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(1.2),
        2: FlexColumnWidth(1.9),
        3: FlexColumnWidth(2.2),
        4: FlexColumnWidth(1.3),
        5: FlexColumnWidth(1.5),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminDesktopShell(
      section: 'Approvals',
      approvalCount:
          AdminApprovalsScreen.pendingCount,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(context),
                child: const Text('Home'),
              ),
              const Text(' / '),
              TextButton(
                onPressed: () {
                  setState(() {
                    _records = false;
                  });
                },
                child: const Text('Room Approvals'),
              ),
              if (_records)
                Text(
                  ' / Records',
                  style: AdminDesktopUI.style(
                    16,
                    weight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Room Approvals',
            style: AdminDesktopUI.style(
              44,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              AdminDesktopUI.button(
                'Pending',
                () {
                  setState(() {
                    _records = false;
                  });
                },
                filled: !_records,
              ),
              const SizedBox(width: 12),
              AdminDesktopUI.button(
                'Records',
                () {
                  setState(() {
                    _records = true;
                  });
                },
                filled: _records,
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_records)
            _recordsTable()
          else
            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 70,
                  child: Column(
                    children: [
                      _pendingTable(),
                      const SizedBox(height: 24),
                      _selectedPanel(),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 30,
                  child: _roomStatusPanel(),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
