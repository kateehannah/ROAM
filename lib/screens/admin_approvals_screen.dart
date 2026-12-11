
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/class_session.dart';
import '../models/reservation.dart';
import '../models/room.dart';
import '../services/reservation_service.dart';
import '../services/room_service.dart';
import '../services/supabase_config.dart';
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
      'Active',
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

    if (status == 'Rejected' || status == 'Inactive') {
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
    this.approvalCount = 0,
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

class AdminApprovalsScreen extends StatefulWidget {
  final String? selectedRoom;

  const AdminApprovalsScreen({
    super.key,
    this.selectedRoom,
  });

  static int pendingCount = 0;

  @override
  State<AdminApprovalsScreen> createState() =>
      _AdminApprovalsScreenState();
}

class _AdminApprovalsScreenState
    extends State<AdminApprovalsScreen> {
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

  bool _records = false;
  bool _loading = false;
  bool _deciding = false;
  String? _error;

  List<Reservation> _reservations = const [];
  List<Room> _rooms = const [];
  Reservation? _selected;

  List<Reservation> get _pending =>
      _reservations.where((r) => r.status == 'pending').toList();

  List<Reservation> get _history =>
      _reservations.where((r) => r.status != 'pending').toList();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!SupabaseConfig.isInitialized) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        ReservationService.instance.getAllReservations(),
        RoomService.instance.getRooms(activeOnly: false),
      ]);

      final reservations = results[0] as List<Reservation>;
      final rooms = results[1] as List<Room>;
      final pending =
          reservations.where((r) => r.status == 'pending').toList();

      if (!mounted) return;
      setState(() {
        _reservations = reservations;
        _rooms = rooms;
        AdminApprovalsScreen.pendingCount = pending.length;
        _selected = _pickSelected(pending);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Reservation? _pickSelected(List<Reservation> pending) {
    if (pending.isEmpty) return null;
    final currentId = _selected?.id;
    if (currentId != null) {
      final match = pending.where((r) => r.id == currentId);
      if (match.isNotEmpty) return match.first;
    }
    final targetRoom = widget.selectedRoom;
    if (targetRoom != null && targetRoom.isNotEmpty) {
      final match = pending.where((r) => r.roomCode == targetRoom);
      if (match.isNotEmpty) return match.first;
    }
    return pending.first;
  }

  String _roomLabel(Reservation r) => r.roomCode ?? r.roomId;

  String _requesterLabel(Reservation r) {
    final name = (r.requesterName ?? '').trim();
    final role = (r.requesterRole ?? '').trim();
    final base = name.isNotEmpty ? name : 'Unknown';
    if (role.isEmpty) return base;
    final cap = '${role[0].toUpperCase()}${role.substring(1)}';
    return '$base ($cap)';
  }

  String _dateTimeLabel(Reservation r) {
    final d = r.reservationDate;
    final dateText = '${_months[d.month - 1]} ${d.day}, ${d.year}';
    return '$dateText · ${formatMinuteRange(r.startMinute, r.endMinute)}';
  }

  Future<void> _decide(
    Reservation request,
    String status, {
    String? note,
  }) async {
    if (_deciding || request.status != 'pending') return;

    if (!SupabaseConfig.isInitialized) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Supabase is not configured.'),
          backgroundColor: AdminDesktopUI.primary,
        ),
      );
      return;
    }

    setState(() {
      _deciding = true;
    });

    try {
      await ReservationService.instance.decideReservation(
        reservationId: request.id,
        status: status,
        note: note,
      );
      await _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'approved'
                ? 'Reservation approved.'
                : 'Reservation rejected.',
          ),
          backgroundColor: AdminDesktopUI.primary,
        ),
      );
    } on PostgrestException catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              'Cannot Complete Decision',
              style: AdminDesktopUI.style(20, weight: FontWeight.w700),
            ),
            content: Text(
              e.message,
              style: AdminDesktopUI.style(14),
            ),
            actions: [
              AdminDesktopUI.button(
                'OK',
                () => Navigator.pop(dialogContext),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AdminDesktopUI.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _deciding = false;
        });
      }
    }
  }

  Future<void> _review(Reservation request) async {
    setState(() {
      _selected = request;
    });

    final noteController = TextEditingController();

    try {
      await showDialog<void>(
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
                      'Room',
                      _roomLabel(request),
                    ),
                    AdminDesktopUI.detailRow(
                      'Requested by',
                      _requesterLabel(request),
                    ),
                    if ((request.block ?? '').trim().isNotEmpty)
                      AdminDesktopUI.detailRow(
                        'Block',
                        request.block!.trim(),
                      ),
                    AdminDesktopUI.detailRow(
                      'Participants',
                      '${request.participants}',
                    ),
                    AdminDesktopUI.detailRow(
                      'Date and Time',
                      _dateTimeLabel(request),
                    ),
                    AdminDesktopUI.detailRow(
                      'Purpose',
                      request.purpose,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Decision note (optional)',
                      style: AdminDesktopUI.style(
                        13,
                        color: AdminDesktopUI.muted,
                        weight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteController,
                      maxLines: 2,
                      decoration: AdminDesktopUI.inputDecoration().copyWith(
                        hintText: 'Add remarks for requester (optional)',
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
                          _deciding
                              ? null
                              : () {
                                  final note = noteController.text;
                                  Navigator.pop(dialogContext);
                                  _decide(
                                    request,
                                    'rejected',
                                    note: note,
                                  );
                                },
                          filled: false,
                          danger: true,
                        ),
                        const SizedBox(width: 12),
                        AdminDesktopUI.button(
                          'Approve',
                          _deciding
                              ? null
                              : () {
                                  final note = noteController.text;
                                  Navigator.pop(dialogContext);
                                  _decide(
                                    request,
                                    'approved',
                                    note: note,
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
    } finally {
      noteController.dispose();
    }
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
          AdminDesktopUI.cell(_roomLabel(request)),
          AdminDesktopUI.cell(_requesterLabel(request)),
          AdminDesktopUI.cell(_dateTimeLabel(request)),
          AdminDesktopUI.cell(request.purpose),
          AdminDesktopUI.badge(request.statusLabel),
          AdminDesktopUI.button(
            'Review',
            () => _review(request),
          ),
        ];
      }).toList(),
      footer: '${_pending.length} requests awaiting administrator approval',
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
                      'Room',
                      _roomLabel(request),
                    ),
                    const SizedBox(height: 18),
                    _smallDetail(
                      'Requested time',
                      _dateTimeLabel(request),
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
                      _requesterLabel(request),
                    ),
                    const SizedBox(height: 18),
                    _smallDetail(
                      'Purpose & Participants',
                      '${request.purpose} · ${request.participants} pax',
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
                _deciding ? null : () => _decide(request, 'rejected'),
                filled: false,
                danger: true,
              ),
              const SizedBox(width: 12),
              AdminDesktopUI.button(
                'Approve',
                _deciding ? null : () => _decide(request, 'approved'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roomStatusPanel() {
    final visibleRooms = _rooms.take(8).toList();

    return AdminDesktopUI.panel(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          AdminDesktopUI.title('Facilities (${_rooms.length})'),
          const SizedBox(height: 18),
          if (visibleRooms.isEmpty)
            Text(
              'No facilities loaded.',
              style: AdminDesktopUI.style(
                13,
                color: AdminDesktopUI.muted,
              ),
            )
          else
            for (final room in visibleRooms) ...[
              Padding(
                padding:
                    const EdgeInsets.symmetric(
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AdminDesktopUI.cell(
                            room.code,
                            bold: true,
                          ),
                          Text(
                            '${room.floorLabel} · ${room.capacity} seats',
                            style: AdminDesktopUI.style(
                              11,
                              color: AdminDesktopUI.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AdminDesktopUI.badge(
                      room.isActive ? 'Active' : 'Inactive',
                    ),
                  ],
                ),
              ),
              const Divider(
                height: 1,
                color: Color(0xFFDDEAF0),
              ),
            ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: AdminDesktopUI.button(
              'Manage Rooms',
              () => Navigator.pop(context, 'Manage rooms'),
              filled: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _recordsTable() {
    return AdminDesktopUI.table(
      [
        'Room',
        'Requested By',
        'Date and Time',
        'Decision Note',
        'Result',
        'Decided By',
      ],
      _history.map((request) {
        final note = (request.decisionNote ?? '').trim();
        final decider = (request.deciderName ?? '').trim();
        return [
          AdminDesktopUI.cell(_roomLabel(request)),
          AdminDesktopUI.cell(_requesterLabel(request)),
          AdminDesktopUI.cell(_dateTimeLabel(request)),
          AdminDesktopUI.cell(note.isNotEmpty ? note : '—'),
          AdminDesktopUI.badge(request.statusLabel),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              AdminDesktopUI.cell(
                decider.isNotEmpty ? decider : 'Administrator',
              ),
              Text(
                'Administrator',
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
          'All decisions require administrator approval',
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
              const Spacer(),
              AdminDesktopUI.button(
                'Refresh',
                _loading ? null : _loadData,
                filled: false,
              ),
            ],
          ),
          if (_loading) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(
              color: AdminDesktopUI.primary,
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            AdminDesktopUI.panel(
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _error!,
                      style: AdminDesktopUI.style(
                        13,
                        color: AdminDesktopUI.red,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AdminDesktopUI.button(
                    'Retry',
                    _loadData,
                    filled: false,
                  ),
                ],
              ),
              padding: 14,
            ),
          ],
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
