import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dotted_border/dotted_border.dart';
import '../models/class_session.dart';
import '../services/auth_service.dart';
import '../services/room_service.dart';
import '../services/supabase_config.dart';
import 'help_support_screen.dart';
<<<<<<< HEAD
=======
import 'edit_profile_screen.dart';
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

// CLASS DATA MODEL
class ScheduleClass {
  final String code;
  final String subject;
  final String time;
  final String room;
  final String? previousRoom;

  const ScheduleClass({
    required this.code,
    required this.subject,
    required this.time,
    required this.room,
    this.previousRoom,
  });

  bool get hasRoomChange => previousRoom != null;
}

class ScheduleScreen extends StatefulWidget {
  final bool hasValidBlock;
<<<<<<< HEAD

  /// Optional. When omitted, the signed-in student's admin-assigned block is
  /// loaded from their profile (there is no default block).
  final String? block;
=======
  final String block;
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

  const ScheduleScreen({
    super.key,
    this.hasValidBlock = true,
<<<<<<< HEAD
    this.block,
=======
this.block = 'CS 3103',
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  });

  @override
  State<ScheduleScreen> createState() =>
      _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const Color primary = Color(0xFF2B6D86);
  static const Color darkBlue = Color(0xFF17485F);
  static const Color header = Color(0xFF4385A0);
  static const Color changedColor = Color(0xFFFBDDD9);
  static const Color red = Color(0xFFB42318);

  bool _isWeekView = true;
  int _selectedDay = 0;

  late bool _hasValidBlock;
  late String _currentBlock;
  bool _isLoading = false;
  String? _loadError;

  final Map<String, List<ScheduleClass>> _schedule = {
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

    _hasValidBlock = widget.hasValidBlock;
<<<<<<< HEAD
    _currentBlock = (widget.block ?? '').trim();
    _isLoading = true;
    _init();
  }

  Future<void> _init() async {
    await _resolveBlockFromProfile();
    await _loadSchedule();
  }

  /// Reads the block the admin assigned to this student (from the enrollment roster).
  Future<void> _resolveBlockFromProfile({bool recheck = false}) async {
    if (!SupabaseConfig.isInitialized ||
        AuthService.instance.currentUser == null) {
      return;
    }

    try {
      final profile = recheck
          ? await AuthService.instance.syncEnrollment()
          : await AuthService.instance.getCurrentProfile(forceRefresh: true);
      if (!mounted) return;
      _currentBlock = (profile?.block ?? '').trim();
      _hasValidBlock = _currentBlock.isNotEmpty;
    } catch (_) {
      if (!mounted) return;
      _hasValidBlock = _currentBlock.isNotEmpty;
    }
  }

  Future<void> _loadSchedule() async {
    if (!SupabaseConfig.isInitialized || !_hasValidBlock) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }
=======
    _currentBlock = widget.block;
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    if (!SupabaseConfig.isInitialized || !_hasValidBlock) return;
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final rows = await RoomService.instance.getSchedulesForBlock(_currentBlock);
      if (!mounted) return;

      final grouped = <String, List<ScheduleClass>>{
        for (final day in _days) day: [],
      };

      for (final session in rows) {
        if (session.dayOfWeek < 0 || session.dayOfWeek >= _days.length) continue;
        final parts = _splitSubject(session.subject);
        grouped[_days[session.dayOfWeek]]!.add(
          ScheduleClass(
            code: parts.$1,
            subject: parts.$2,
            time: formatMinuteRange(session.startMinute, session.endMinute),
            room: session.roomCode ?? 'TBA',
          ),
        );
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
        _loadError = 'Could not load class schedule: $e';
        _isLoading = false;
      });
    }
  }

  (String, String) _splitSubject(String raw) {
    final sepIndex = raw.contains(' – ')
        ? raw.indexOf(' – ')
        : raw.indexOf(' - ');
    if (sepIndex <= 0) return (raw, raw);
    return (
      raw.substring(0, sepIndex).trim(),
      raw.substring(sepIndex + 3).trim(),
    );
  }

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

  // MONDAY TO SUNDAY SELECTOR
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
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: selected ? darkBlue : header,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    setState(() {
                      _selectedDay = index;
                    });
                  },
                  child: SizedBox(
                    height: 28,
                    child: Center(
                      child: Text(
                        _shortDays[index],
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : darkBlue,
                        ),
                      ),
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

  // CLASS DETAILS AND ROOM CHANGE DIALOG
  void _showClassDetails(ScheduleClass item) {
    final bool changed = item.hasRoomChange;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor:
              changed ? changedColor : Colors.white,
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
                if (changed) ...[
                  Text(
                    'Room changed',
                    style: GoogleFonts.poppins(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: darkBlue,
                    ),
                  ),
                  Text(
                    item.code,
                    style: GoogleFonts.poppins(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                ] else ...[
                  Text(
                    '${item.code} - ${item.subject}',
                    style: GoogleFonts.poppins(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: darkBlue,
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                Text(
                  changed
                      ? 'From ${item.previousRoom} to '
                          '${item.room}, at ${item.time}'
                      : 'Room ${item.room} at ${item.time}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 40),

                // CLOSE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: changed
                          ? Colors.white
                          : darkBlue,
                      foregroundColor: changed
                          ? darkBlue
                          : Colors.white,
                      elevation: 3,
                      side: changed
                          ? const BorderSide(color: red)
                          : BorderSide.none,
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

  // CLASS CARD
  Widget _classCard(ScheduleClass item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Material(
        color: item.hasRoomChange
            ? changedColor
            : Colors.white,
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
            _showClassDetails(item);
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
  Widget _wrongBlockActions() {
  return Column(
    children: [
      SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
  onPressed: () async {
<<<<<<< HEAD
    setState(() {
      _isLoading = true;
      _hasValidBlock = true;
    });
    await _resolveBlockFromProfile(recheck: true);
    await _loadSchedule();
  },
=======
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => EditProfileScreen(
        block: _currentBlock,
      ),
    ),
  );

  if (!mounted) return;

  if (result is Map && result['block'] is String) {
    final nextBlock = (result['block'] as String).trim().toUpperCase();
    final nextName = (result['fullName'] as String?)?.trim();
    final nextProgram = (result['program'] as String?)?.trim();
    final nextContact = (result['contact'] as String?)?.trim();

    if (SupabaseConfig.isInitialized &&
        AuthService.instance.currentUser != null &&
        nextBlock.isNotEmpty) {
      try {
        final cached = AuthService.instance.cachedProfile;
        await AuthService.instance.updateProfile(
          fullName: (nextName != null && nextName.isNotEmpty)
              ? nextName
              : (cached?.fullName ?? ''),
          program: nextProgram,
          block: nextBlock,
          contact: nextContact,
        );
      } catch (_) {
        // Keep local block update if remote profile sync fails.
      }
      if (!mounted) return;
    }

    setState(() {
      _currentBlock = nextBlock;
      _hasValidBlock = _currentBlock.isNotEmpty;
    });
    _loadSchedule();
  }
},
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2B6D86),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Text(
<<<<<<< HEAD
            'Check again',
=======
            'Edit program and block',
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),

      const SizedBox(height: 12),

      SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HelpSupportScreen(),
      ),
    );
  },
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF2B6D86),
            side: const BorderSide(
              color: Color(0xFF2B6D86),
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Text(
            'Contact support',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  );
}
Widget _wrongBlockCard() {
  return DottedBorder(
    options: RoundedRectDottedBorderOptions(
      radius: const Radius.circular(18),
      color: red,
      strokeWidth: 1.5,
      dashPattern: const [5, 4],
      padding: EdgeInsets.zero,
    ),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 40,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            'Schedule not available',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: red,
            ),
          ),

          const SizedBox(height: 10),

          Text(
<<<<<<< HEAD
            'You are not assigned to a block yet. Your block and '
            'schedule are set by the admin from the enrollment list. '
            'Make sure your name and SR-code (Profile > Edit profile) '
            'match your enrollment record, then tap Check again, '
            'or contact support.',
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
  // DAY SECTION
  Widget _daySection(String day) {
    final classes = _schedule[day] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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

        if (classes.isEmpty)
          Container(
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
                  size: 42,
                  color: primary,
                ),

                const SizedBox(height: 12),

                Text(
                  'No scheduled classes',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'You have no classes for this day.',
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
          ...classes.map(_classCard),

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
    Navigator.pop(context, {
      'block': _currentBlock,
      'hasValidBlock': _hasValidBlock,
    });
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

                      // WRONG BLOCK STATE
if (!_hasValidBlock) ...[
  _wrongBlockCard(),

  const SizedBox(height: 30),

  _wrongBlockActions(),
],

// DAY VIEW
if (_hasValidBlock && _isLoading) ...[
  const Padding(
    padding: EdgeInsets.only(top: 50),
    child: Center(child: CircularProgressIndicator(color: primary)),
  ),
] else if (_hasValidBlock && _loadError != null) ...[
  Padding(
    padding: const EdgeInsets.only(top: 30),
    child: Center(
      child: Column(
        children: [
          Text(
            _loadError!,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 12, color: red),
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
  if (_hasValidBlock && !_isWeekView) ...[
    _daySelector(),

    const SizedBox(height: 18),

    _daySection(_days[_selectedDay]),
  ],

  // WEEK VIEW
  if (_hasValidBlock && _isWeekView) ...[
    if (_days.every((day) => _schedule[day]!.isEmpty))
      _daySection(_days[_selectedDay])
    else
      ..._days
          .where((day) => _schedule[day]!.isNotEmpty)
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
