
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/class_session.dart';
import '../models/reservation.dart';
import '../models/room.dart';
import '../services/auth_service.dart';
import '../services/reservation_service.dart';
import '../services/room_service.dart';
import '../services/supabase_config.dart';

class FacultyRoomsScreen extends StatefulWidget {
  final String initialPage;

const FacultyRoomsScreen({
  super.key,
  this.initialPage = 'rooms',
});

  @override
  State<FacultyRoomsScreen> createState() =>
      _FacultyRoomsScreenState();
}

class _FacultyRoomsScreenState
    extends State<FacultyRoomsScreen> {
  static const primary = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const header = Color(0xFF4385A0);
  static const green = Color(0xFF3C9472);
  static const lightGreen = Color(0xFFE1F4E9);
  static const pink = Color(0xFFFBDDD9);

  final _searchController = TextEditingController();
  final _participantsController =
      TextEditingController(text: '40');
  final _customPurposeController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  late String _page;

  List<Room> _rooms = [];
  bool _isLoadingRooms = false;
  String? _roomsError;

  List<DayTimeSlot> _timeline = [];
  bool _isLoadingTimeline = false;
  String? _timelineError;

  List<Reservation> _myReservations = [];
  bool _isLoadingReservations = false;
  String? _reservationsError;
  String _statusFilter = 'all';
  bool _isSubmittingBooking = false;
  bool _isStudentRestricted = false;
  bool _checkingRole = false;
  bool _restrictionDialogShown = false;
  StreamSubscription<List<Reservation>>? _reservationsSub;

  late DateTime _selectedDate;
  late DateTime _focusedDate;
  CalendarFormat _calendarFormat = CalendarFormat.week;

  String _search = '';

  int _selectedFloor = 0;

  Room? _selectedRoom;

  String _selectedBlock = 'CS 3103';
  String _purpose = 'Make-up class';

  late DateTime _bookingDate;

  int _start = 780;
  int _end = 900;

  final List<String> _days = [
    'Mon', 'Tue', 'Wed', 'Thu',
    'Fri', 'Sat', 'Sun',
  ];

  final List<String> _fullDays = [
    'Monday', 'Tuesday', 'Wednesday',
    'Thursday', 'Friday', 'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _selectedDate = today;
    _focusedDate = today;
    _bookingDate = today;

    final cached = AuthService.instance.cachedProfile;
    final cachedBlock = cached?.block?.trim();
    if (cachedBlock != null && cachedBlock.isNotEmpty) {
      _selectedBlock = cachedBlock;
    }

    if (cached?.role.toLowerCase() == 'student') {
      _isStudentRestricted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showStudentRestrictionDialog();
      });
      return;
    }

    if (cached == null &&
        SupabaseConfig.isInitialized &&
        AuthService.instance.currentUser != null) {
      _checkingRole = true;
      _verifyRoleAndLoad();
      return;
    }

    _loadRooms();
    _loadMyReservations();
    _subscribeToMyReservations();
  }

  Future<void> _verifyRoleAndLoad() async {
    try {
      final profile =
          await AuthService.instance.getCurrentProfile(forceRefresh: true);
      if (!mounted) return;
      if (profile?.role.toLowerCase() == 'student') {
        setState(() {
          _checkingRole = false;
          _isStudentRestricted = true;
        });
        _showStudentRestrictionDialog();
        return;
      }
      final block = profile?.block?.trim();
      setState(() {
        _checkingRole = false;
        if (block != null && block.isNotEmpty) {
          _selectedBlock = block;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _checkingRole = false;
      });
    }

    _loadRooms();
    _loadMyReservations();
    _subscribeToMyReservations();
  }

  Future<void> _showStudentRestrictionDialog() async {
    if (_restrictionDialogShown || !mounted) return;
    _restrictionDialogShown = true;

    await showDialog<void>(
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
                  'Access Restricted',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Room bookings and reservations are available to faculty members only.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Go Back',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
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

  Future<void> _loadMyReservations() async {
    if (!SupabaseConfig.isInitialized ||
        AuthService.instance.currentUser == null) {
      return;
    }

    setState(() {
      _isLoadingReservations = true;
      _reservationsError = null;
    });

    try {
      final rows = await ReservationService.instance.getMyReservations();
      if (!mounted) return;
      setState(() {
        _myReservations = rows;
        _isLoadingReservations = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _reservationsError = 'Could not load reservations: $e';
        _isLoadingReservations = false;
      });
    }
  }

  void _subscribeToMyReservations() {
    if (!SupabaseConfig.isInitialized ||
        AuthService.instance.currentUser == null) {
      return;
    }

    _reservationsSub?.cancel();
    _reservationsSub =
        ReservationService.instance.watchMyReservations().listen(
      (rows) {
        if (!mounted) return;
        setState(() {
          _myReservations = rows;
          _isLoadingReservations = false;
          _reservationsError = null;
        });
      },
      onError: (_) {
        // Keep existing list if realtime stream reconnects.
      },
    );
  }

  Future<void> _loadRooms() async {
    if (!SupabaseConfig.isInitialized) return;

    setState(() {
      _isLoadingRooms = true;
      _roomsError = null;
    });

    try {
      final rooms = await RoomService.instance.getRooms();
      if (!mounted) return;
      setState(() {
        _rooms = rooms;
        _isLoadingRooms = false;
        if (_selectedRoom == null && rooms.isNotEmpty) {
          _selectedRoom = rooms.first;
        }
      });
      if (_page == 'schedule' && _selectedRoom != null) {
        _loadRoomTimeline();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _roomsError = 'Could not load rooms: $e';
        _isLoadingRooms = false;
      });
    }
  }

  Future<void> _loadRoomTimeline() async {
    final room = _selectedRoom;
    if (room == null) return;

    if (!SupabaseConfig.isInitialized) {
      setState(() {
        _timeline = buildDayTimeline(const []);
        _isLoadingTimeline = false;
        _timelineError = null;
      });
      return;
    }

    setState(() {
      _isLoadingTimeline = true;
      _timelineError = null;
    });

    try {
      final timeline = await RoomService.instance.getRoomTimeline(
        room.id,
        _selectedDate,
      );
      if (!mounted) return;
      setState(() {
        _timeline = timeline;
        _isLoadingTimeline = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _timelineError = 'Could not load room schedule: $e';
        _isLoadingTimeline = false;
      });
    }
  }

  @override
  void dispose() {
    _reservationsSub?.cancel();
    _searchController.dispose();
    _participantsController.dispose();
    _customPurposeController.dispose();
    super.dispose();
  }

  String _time(int minutes) => formatMinuteOfDay(minutes);

  String _dateText(DateTime date) {
    return '${_days[date.weekday - 1]} ${_monthDayText(date)}';
  }

  String _monthDayText(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}';
  }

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

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: header),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _title(
    String first,
    String second, {
    double size = 46,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          first,
          style: _style(
            size,
            color: primary,
            weight: FontWeight.w800,
          ).copyWith(height: 1.05),
        ),
        Text(
          second,
          style: _style(
            size,
            weight: FontWeight.w800,
          ).copyWith(height: 1.05),
        ),
      ],
    );
  }

  Widget _button(
    String text,
    VoidCallback? onTap, {
    bool outlined = false,
    bool loading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              outlined ? Colors.white : darkBlue,
          foregroundColor:
              outlined ? darkBlue : Colors.white,
          elevation: 3,
          side: BorderSide(
            color: outlined ? header : darkBlue,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                text,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _pill(
    String text,
    bool selected,
    VoidCallback onTap, {
    bool bookingButton = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 33,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: bookingButton ? 10 : 9,
        ),
        decoration: BoxDecoration(
          color: selected ? darkBlue : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: header),
        ),
        child: Text(
          text,
          style: _style(
            10,
            color: selected ? Colors.white : darkBlue,
            weight: bookingButton
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Color _statusBg(String status) {
    switch (status) {
      case 'approved':
        return const Color(0xFFDFF3EA);
      case 'rejected':
        return const Color(0xFFFCE7E5);
      default:
        return const Color(0xFFFFEEC6);
    }
  }

  Color _statusFg(String status) {
    switch (status) {
      case 'approved':
        return const Color(0xFF1B684D);
      case 'rejected':
        return const Color(0xFFA13232);
      default:
        return const Color(0xFF805A13);
    }
  }

  Widget _card({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? status,
    Color? statusBg,
    Color? statusFg,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Material(
        color: Colors.white,
        elevation: 4,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: const BorderSide(
            color: header,
            width: 1.4,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 14,
            ),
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
                          13,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: _style(
                          10,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ),

                if (status != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusBg ?? lightGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: _style(
                        10,
                        color: statusFg ?? green,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),

                const SizedBox(width: 12),

                const Icon(
                  Icons.arrow_forward,
                  color: header,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ROOM AVAILABILITY PAGE (RoomHub)
  Widget _roomsPage() {
    final query = _search.toUpperCase().trim();

    final visibleRooms = _rooms.where((room) {
      final floorMatches = _selectedFloor == 0 ||
          room.floor == _selectedFloor;

      final searchMatches = query.isEmpty ||
          room.code.toUpperCase().contains(query) ||
          room.roomType.toUpperCase().contains(query) ||
          room.equipment.any((item) => item.toUpperCase().contains(query));

      return floorMatches && searchMatches;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title('Room', 'Availability', size: 43),

        const SizedBox(height: 10),

        Text(
          'All CICS rooms & equipment. Tap a room to check its schedule.',
          style: _style(12),
        ),

        const SizedBox(height: 18),

        Text('Search room or equipment', style: _style(11)),

        const SizedBox(height: 5),

        SizedBox(
          height: 40,
          child: TextField(
            controller: _searchController,
            style: _style(12),
            decoration: _inputDecoration(),
            onChanged: (value) {
              setState(() {
                _search = value;
                if (value.trim().isNotEmpty) {
                  _selectedFloor = 0;
                }
              });
            },
          ),
        ),

        const SizedBox(height: 12),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int floor = 0; floor <= 5; floor++) ...[
                _pill(
                  floor == 0 ? 'All' : '${floor}F',
                  _selectedFloor == floor,
                  () {
                    setState(() {
                      _selectedFloor = floor;
                      _search = '';
                      _searchController.clear();
                    });
                    FocusScope.of(context).unfocus();
                  },
                ),
                const SizedBox(width: 7),
              ],

              _pill(
                'My bookings',
                true,
                () {
                  FocusScope.of(context).unfocus();
                  setState(() {
                    _page = 'bookings';
                  });
                },
                bookingButton: true,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        if (_isLoadingRooms)
          const Padding(
            padding: EdgeInsets.only(top: 60),
            child: Center(
              child: CircularProgressIndicator(color: primary),
            ),
          )
        else if (_roomsError != null)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Center(
              child: Column(
                children: [
                  Text(
                    _roomsError!,
                    textAlign: TextAlign.center,
                    style: _style(12, color: const Color(0xFFB42318)),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: 140,
                    child: _button('Retry', _loadRooms),
                  ),
                ],
              ),
            ),
          )
        else if (visibleRooms.isEmpty)
          Center(
            child: Text(
              'No matching rooms found.',
              style: _style(13),
            ),
          )
        else
          for (final room in visibleRooms)
            _card(
              title: room.code,
              subtitle: room.equipment.isEmpty
                  ? '${room.floorLabel} · ${room.roomType} · ${room.capacity} seats'
                  : '${room.floorLabel} · ${room.roomType} · ${room.capacity} seats\n${room.equipment.join(' · ')}',
              onTap: () {
                FocusScope.of(context).unfocus();

                setState(() {
                  _selectedRoom = room;
                  _page = 'schedule';
                });
                _loadRoomTimeline();
              },
            ),
      ],
    );
  }

  // CALENDAR DATE SELECTOR (AvailCheck)
  Widget _dateSelector() {
    final now = DateTime.now();
    final firstDay = DateTime(now.year - 1, 1, 1);
    final lastDay = DateTime(now.year + 1, 12, 31);
    final clampedFocus = _focusedDate.isBefore(firstDay)
        ? firstDay
        : (_focusedDate.isAfter(lastDay) ? lastDay : _focusedDate);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: header, width: 1.3),
      ),
      child: TableCalendar(
        firstDay: firstDay,
        lastDay: lastDay,
        focusedDay: clampedFocus,
        calendarFormat: _calendarFormat,
        availableCalendarFormats: const {
          CalendarFormat.week: 'Week',
          CalendarFormat.month: 'Month',
        },
        selectedDayPredicate: (day) => isSameDay(day, _selectedDate),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDate = DateTime(
              selectedDay.year,
              selectedDay.month,
              selectedDay.day,
            );
            _focusedDate = focusedDay;
          });
          _loadRoomTimeline();
        },
        onFormatChanged: (format) {
          setState(() {
            _calendarFormat = format;
          });
        },
        onPageChanged: (focusedDay) {
          _focusedDate = focusedDay;
        },
        headerStyle: HeaderStyle(
          titleCentered: true,
          formatButtonVisible: true,
          formatButtonShowsNext: false,
          titleTextStyle: _style(13, weight: FontWeight.w700),
          formatButtonTextStyle: _style(11, color: darkBlue, weight: FontWeight.w600),
          formatButtonDecoration: BoxDecoration(
            border: Border.all(color: header),
            borderRadius: BorderRadius.circular(10),
          ),
          leftChevronIcon: const Icon(Icons.chevron_left, color: darkBlue),
          rightChevronIcon: const Icon(Icons.chevron_right, color: darkBlue),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: _style(10, weight: FontWeight.w600),
          weekendStyle: _style(10, color: primary, weight: FontWeight.w600),
        ),
        calendarStyle: CalendarStyle(
          defaultTextStyle: _style(12),
          weekendTextStyle: _style(12, color: primary),
          outsideTextStyle: _style(12, color: Colors.grey),
          todayDecoration: BoxDecoration(
            color: const Color(0xFFD9EAF1),
            shape: BoxShape.circle,
            border: Border.all(color: header),
          ),
          todayTextStyle: _style(12, weight: FontWeight.w700),
          selectedDecoration: const BoxDecoration(
            color: darkBlue,
            shape: BoxShape.circle,
          ),
          selectedTextStyle: _style(12, color: Colors.white, weight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _legend(
    String label,
    Color color,
    Color borderColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Text(label, style: _style(10)),
    );
  }

  // ROOM TIME SLOT
  Widget _slotCard(
    DayTimeSlot slot,
    DateTime date,
  ) {
    final occupied = slot.occupied;
    final isClass = occupied?.source == 'class_schedule';

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 69,
            child: Text(
              '${_time(slot.startMinute)}–\n${_time(slot.endMinute)}',
              style: _style(
                10,
                weight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: slot.isAvailable
                ? GestureDetector(
                    onTap: () {
                      _showAvailableSlot(slot, date);
                    },
                    child: DottedBorder(
                      options:
                          const RoundedRectDottedBorderOptions(
                        radius: Radius.circular(14),
                        color: green,
                        strokeWidth: 1.8,
                        dashPattern: [5, 4],
                        padding: EdgeInsets.zero,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: lightGreen,
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Available',
                                style: _style(
                                  12,
                                  color: const Color(0xFF236047),
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              'Tap to book',
                              style: _style(
                                10,
                                color: const Color(0xFF236047),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: isClass
                          ? Colors.white
                          : const Color(0xFFF3F9FC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isClass ? header : primary,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                occupied!.label,
                                style: _style(
                                  12,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                occupied.details,
                                style: _style(10, color: primary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isClass
                                ? const Color(0xFFD9EAF1)
                                : const Color(0xFFFFF3CD),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isClass ? 'Class' : 'Approved',
                            style: _style(
                              9,
                              color: isClass ? darkBlue : const Color(0xFF7A5A00),
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ROOM SCHEDULE PAGE (AvailCheck)
  Widget _schedulePage() {
    final room = _selectedRoom;
    if (room == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Center(
          child: _isLoadingRooms
              ? const CircularProgressIndicator(color: primary)
              : Text('No room selected.', style: _style(13)),
        ),
      );
    }
    final date = _selectedDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title(
          room.code,
          'Room Schedule',
          size: 39,
        ),

        const SizedBox(height: 12),

        Text(
          '${room.roomType} · ${room.floorLabel} · '
          '${room.capacity} seats',
          style: _style(11, weight: FontWeight.w600),
        ),

        if (room.equipment.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in room.equipment)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: header),
                  ),
                  child: Text(item, style: _style(10)),
                ),
            ],
          ),
        ],

        const SizedBox(height: 16),

        _dateSelector(),

        const SizedBox(height: 18),

        Text(
          '${_fullDays[date.weekday - 1].toUpperCase()}, '
          '${_monthDayText(date).toUpperCase()}',
          style: _style(
            14,
            weight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _legend(
              'Fixed class',
              const Color(0xFFD9EAF1),
              header,
            ),
            _legend(
              'Approved',
              const Color(0xFFFFF3CD),
              primary,
            ),
            _legend(
              'Available',
              lightGreen,
              green,
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (_isLoadingTimeline)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(
              child: CircularProgressIndicator(color: primary),
            ),
          )
        else if (_timelineError != null)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Center(
              child: Column(
                children: [
                  Text(
                    _timelineError!,
                    textAlign: TextAlign.center,
                    style: _style(12, color: const Color(0xFFB42318)),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 140,
                    child: _button('Retry', _loadRoomTimeline),
                  ),
                ],
              ),
            ),
          )
        else
          for (final slot in _timeline)
            _slotCard(slot, date),
      ],
    );
  }

  // REUSABLE DETAILS POP-UP
  void _showPopup({
    required String title,
    required String subtitle,
    required String message,
    String? actionText,
    VoidCallback? onAction,
    bool error = false,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: error ? pink : Colors.white,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: _style(
                    21,
                    weight: FontWeight.w700,
                  ),
                ),

                Text(
                  subtitle,
                  style: _style(
                    20,
                    color: primary,
                    weight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  message,
                  style: _style(12),
                ),

                const SizedBox(height: 20),

                if (actionText != null) ...[
                  _button(
                    actionText,
                    () {
                      Navigator.pop(dialogContext);
                      onAction?.call();
                    },
                  ),
                  const SizedBox(height: 10),
                ],

                _button(
                  'Close',
                  () {
                    Navigator.pop(dialogContext);
                  },
                  outlined: actionText != null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // AVAILABLE SLOT POP-UP
  void _showAvailableSlot(
    DayTimeSlot slot,
    DateTime date,
  ) {
    _showPopup(
      title: 'Available',
      subtitle: _selectedRoom!.code,
      message:
          '${_dateText(date)}, '
          '${_time(slot.startMinute)}–${_time(slot.endMinute)}\n'
          'No scheduled class or approved reservation in this slot.',
      actionText: 'Book this slot',
      onAction: () {
        setState(() {
          _bookingDate = date;
          _start = slot.startMinute;
          _end = slot.endMinute;
          _selectedBlock = 'CS 3103';
          _purpose = 'Make-up class';

          _participantsController.text =
              _selectedRoom!.capacity >= 40
                  ? '40'
                  : '${_selectedRoom!.capacity}';

          _page = 'booking';
        });
      },
    );
  }

  Widget _formField(
    String label,
    Widget child,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _style(11)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  Widget _dropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      isExpanded: true,
      style: _style(12),
      decoration: _inputDecoration(),
      dropdownColor: Colors.white,
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: primary,
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _bookingDate.isBefore(today) ? today : _bookingDate;

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      setState(() {
        _bookingDate = date;
      });
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final value = isStart ? _start : _end;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: value ~/ 60,
        minute: value % 60,
      ),
    );

    if (time == null || !mounted) return;

    setState(() {
      final minutes = time.hour * 60 + time.minute;

      if (isStart) {
        _start = minutes;
      } else {
        _end = minutes;
      }
    });
  }

  Widget _pickerField(
    String text,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: header),
        ),
        child: Text(text, style: _style(12)),
      ),
    );
  }

  // URGENT BOOKING FORM
  Widget _bookingPage() {
    final room = _selectedRoom;
    if (room == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Center(
          child: _isLoadingRooms
              ? const CircularProgressIndicator(color: primary)
              : Text('No rooms available.', style: _style(13)),
        ),
      );
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Room', 'Reservation', size: 46),

          const SizedBox(height: 25),

          _formField(
            'Room',
            _dropdown<Room>(
              value: room,
              items: _rooms.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item.code),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedRoom = value;
                  });
                }
              },
            ),
          ),

          Builder(
            builder: (context) {
              final blockOptions = <String>{
                'CS 3103',
                'CS 3101',
                'IT 3201',
                'IT 3-A',
                'IT 3-B',
                'CS 2-A',
                _selectedBlock,
              }.toList();

              return _formField(
                'Year and Block Section',
                _dropdown<String>(
                  value: _selectedBlock,
                  items: blockOptions.map((block) {
                    return DropdownMenuItem(
                      value: block,
                      child: Text(block),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedBlock = value;
                      });
                    }
                  },
                ),
              );
            },
          ),

          _formField(
            'Date',
            _pickerField(
              '${_dateText(_bookingDate)}, '
              '${_bookingDate.year}',
              _pickDate,
            ),
          ),

          Row(
            children: [
              Expanded(
                child: _formField(
                  'Start',
                  _pickerField(
                    _time(_start),
                    () {
                      _pickTime(true);
                    },
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: _formField(
                  'End',
                  _pickerField(
                    _time(_end),
                    () {
                      _pickTime(false);
                    },
                  ),
                ),
              ),
            ],
          ),

          _formField(
            'Purpose',
            _dropdown<String>(
              value: _purpose,
              items: const [
                'Make-up class',
                'Group activity',
                'Consultation',
                'Meeting',
                'Special class',
                'Study session',
                'Other',
              ].map((purpose) {
                return DropdownMenuItem(
                  value: purpose,
                  child: Text(purpose),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _purpose = value;
                  });
                }
              },
            ),
          ),

          if (_purpose == 'Other')
            _formField(
              'Specify purpose',
              TextFormField(
                controller: _customPurposeController,
                style: _style(12),
                decoration: _inputDecoration().copyWith(
                  hintText: 'Enter activity purpose',
                ),
                validator: (value) {
                  if (_purpose == 'Other' &&
                      (value == null || value.trim().isEmpty)) {
                    return 'Please specify your purpose.';
                  }
                  return null;
                },
              ),
            ),

          _formField(
            'Participants',
            TextFormField(
              controller: _participantsController,
              keyboardType: TextInputType.number,
              style: _style(12),
              decoration: _inputDecoration(),
              validator: (value) {
                final count = int.tryParse(
                  value?.trim() ?? '',
                );

                if (count == null || count <= 0) {
                  return 'Enter a valid number.';
                }

                if (count > room.capacity) {
                  return 'Maximum ${room.capacity} participants.';
                }

                return null;
              },
            ),
          ),

          const SizedBox(height: 12),

          Center(
            child: SizedBox(
              width: 280,
              child: _button(
                'Check and submit',
                _checkAndBook,
                loading: _isSubmittingBooking,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BOOKING CONFLICT VALIDATION & SUBMISSION (RoomReserve)
  Future<void> _checkAndBook() async {
    if (_isSubmittingBooking || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final room = _selectedRoom!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (_bookingDate.isBefore(today)) {
      _showPopup(
        title: 'Invalid date',
        subtitle: room.code,
        message: 'Please select today or a future date.',
        error: true,
      );
      return;
    }

    if (_end <= _start ||
        _start < 420 ||
        _end > 1080) {
      _showPopup(
        title: 'Invalid time',
        subtitle: room.code,
        message:
            'Select a valid start and end time '
            'between 7:00 AM and 6:00 PM.',
        error: true,
      );
      return;
    }

    final finalPurpose = _purpose == 'Other'
        ? _customPurposeController.text.trim()
        : _purpose;
    final participants = int.parse(_participantsController.text.trim());

    setState(() {
      _isSubmittingBooking = true;
    });

    try {
      final conflicts = await ReservationService.instance.checkConflicts(
        roomId: room.id,
        date: _bookingDate,
        startMinute: _start,
        endMinute: _end,
      );

      if (!mounted) return;
      if (conflicts.isNotEmpty) {
        final first = conflicts.first;
        _showConflict(
          'Occupied ${formatMinuteRange(first.startMinute, first.endMinute)} '
          'by ${first.label}. Choose another time or room.',
        );
        return;
      }

      final created = await ReservationService.instance.submitReservation(
        roomId: room.id,
        date: _bookingDate,
        startMinute: _start,
        endMinute: _end,
        participants: participants,
        purpose: finalPurpose,
        block: _selectedBlock,
      );

      if (!mounted) return;
      await Future.wait([
        _loadMyReservations(),
        _loadRoomTimeline(),
      ]);

      if (!mounted) return;
      _showReservationDetails(created, justSubmitted: true);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      final isConflict = e.message.toLowerCase().contains('conflict') ||
          e.message.toLowerCase().contains('occupied');
      if (isConflict) {
        _showConflict(e.message);
      } else {
        _showPopup(
          title: 'Could not submit',
          subtitle: room.code,
          message: e.message,
          error: true,
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      _showPopup(
        title: 'Authentication required',
        subtitle: room.code,
        message: e.message,
        error: true,
      );
    } catch (e) {
      if (!mounted) return;
      _showPopup(
        title: 'Could not submit',
        subtitle: room.code,
        message: '$e',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingBooking = false;
        });
      }
    }
  }

  void _showConflict(String message) {
    _showPopup(
      title: 'Room not available',
      subtitle: _selectedRoom!.code,
      message: message,
      error: true,
      actionText: 'Choose another room',
      onAction: () {
        setState(() {
          _page = 'rooms';
        });
      },
    );
  }

  // RESERVATION DETAILS & CONFIRMATION
  void _showReservationDetails(
    Reservation reservation, {
    bool justSubmitted = false,
  }) {
    final roomLabel = reservation.roomCode ?? _selectedRoom?.code ?? 'Room';
    final timeText = formatMinuteRange(
      reservation.startMinute,
      reservation.endMinute,
    );

    final details = StringBuffer()
      ..writeln('${_dateText(reservation.reservationDate)}, $timeText')
      ..writeln('Purpose: ${reservation.purpose}')
      ..writeln('Participants: ${reservation.participants}')
      ..writeln(
        justSubmitted
            ? 'Status: Pending administrator approval.'
            : 'Status: ${reservation.statusLabel}',
      );

    if (reservation.block != null && reservation.block!.trim().isNotEmpty) {
      details.writeln('Block: ${reservation.block}');
    }
    if (reservation.deciderName != null &&
        reservation.deciderName!.trim().isNotEmpty) {
      details.writeln('Reviewed by: ${reservation.deciderName}');
    }
    if (reservation.decisionNote != null &&
        reservation.decisionNote!.trim().isNotEmpty) {
      details.writeln('Note: ${reservation.decisionNote}');
    }

    _showPopup(
      title: justSubmitted ? 'Request submitted' : 'Reservation details',
      subtitle: roomLabel,
      message: details.toString().trim(),
      actionText: justSubmitted ? 'View my bookings' : null,
      onAction: () {
        setState(() {
          _page = 'bookings';
        });
      },
    );
  }

  // MY BOOKINGS PAGE (ReserveTrack)
  Widget _bookingsPage() {
    final filtered = _statusFilter == 'all'
        ? _myReservations
        : _myReservations
            .where((r) => r.status == _statusFilter)
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title('My', 'Bookings', size: 56),

        const SizedBox(height: 22),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in const [
                ('all', 'All'),
                ('pending', 'Pending'),
                ('approved', 'Approved'),
                ('rejected', 'Rejected'),
              ]) ...[
                _pill(
                  filter.$2,
                  _statusFilter == filter.$1,
                  () {
                    setState(() {
                      _statusFilter = filter.$1;
                    });
                  },
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),

        const SizedBox(height: 16),

        if (_isLoadingReservations)
          const Padding(
            padding: EdgeInsets.only(top: 80),
            child: Center(
              child: CircularProgressIndicator(color: primary),
            ),
          )
        else if (_reservationsError != null)
          Padding(
            padding: const EdgeInsets.only(top: 50),
            child: Center(
              child: Column(
                children: [
                  Text(
                    _reservationsError!,
                    textAlign: TextAlign.center,
                    style: _style(12, color: const Color(0xFFB42318)),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 140,
                    child: _button('Retry', _loadMyReservations),
                  ),
                ],
              ),
            ),
          )
        else if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 120),
            child: Center(
              child: Column(
                children: [
                  Text(
                    _statusFilter == 'all'
                        ? 'No bookings yet'
                        : 'No $_statusFilter requests',
                    style: _style(
                      18,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your room reservation requests and history will appear here.',
                    style: _style(12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          for (final reservation in filtered)
            _card(
              title:
                  '${reservation.roomCode ?? 'Room'} · '
                  '${_dateText(reservation.reservationDate)}',
              subtitle:
                  '${formatMinuteRange(reservation.startMinute, reservation.endMinute)} · '
                  '${reservation.purpose}',
              status: reservation.statusLabel,
              statusBg: _statusBg(reservation.status),
              statusFg: _statusFg(reservation.status),
              onTap: () {
                _showReservationDetails(reservation);
              },
            ),
      ],
    );
  }

  // INTERNAL PAGE NAVIGATION
  void _goBack() {
    FocusScope.of(context).unfocus();

    if (_page == 'rooms') {
      Navigator.pop(context);
      return;
    }

    final shouldReloadSchedule = _page == 'booking';
    setState(() {
      if (_page == 'booking') {
        _selectedDate = DateTime(
          _bookingDate.year,
          _bookingDate.month,
          _bookingDate.day,
        );
        _focusedDate = _selectedDate;
        _page = 'schedule';
      } else {
        _page = 'rooms';
      }
    });

    if (shouldReloadSchedule) {
      _loadRoomTimeline();
    }
  }

  Widget _currentPage() {
    switch (_page) {
      case 'schedule':
        return _schedulePage();

      case 'booking':
        return _bookingPage();

      case 'bookings':
        return _bookingsPage();

      default:
        return _roomsPage();
    }
  }

  // Room availability and reservations are for faculty only.
  Widget _facultyOnlyNotice() {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5FA),
      appBar: AppBar(
        backgroundColor: header,
        foregroundColor: Colors.white,
        title: Text(
          'Rooms',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Room bookings and reservations are available to faculty members only.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: darkBlue,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else {
                    _showStudentRestrictionDialog();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingRole) {
      return const Scaffold(
        backgroundColor: Color(0xFFE8F5FA),
        body: Center(
          child: CircularProgressIndicator(color: darkBlue),
        ),
      );
    }

    if (_isStudentRestricted ||
        AuthService.instance.cachedProfile?.role.toLowerCase() == 'student') {
      return _facultyOnlyNotice();
    }

    return PopScope(
      canPop: _page == 'rooms',
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _goBack();
        }
      },
      child: Scaffold(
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
                        onPressed: _goBack,
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),

                      Text(
                        'Rooms',
                        style: _style(
                          18,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // MAIN CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey(_page),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 18,
                    ),
                    child: _currentPage(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
