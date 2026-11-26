
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dotted_border/dotted_border.dart';

class FacultyRoom {
  final String name;
  final int floor;
  final int capacity;
  final String type;

  const FacultyRoom(
    this.name,
    this.floor,
    this.capacity,
    this.type,
  );

  String get displayName =>
      name.startsWith('ROOM')
          ? name.replaceFirst('ROOM', 'CICS')
          : name;
}

class RoomSlot {
  final int start;
  final int end;
  final String? subject;
  final String? details;

  const RoomSlot(
    this.start,
    this.end, {
    this.subject,
    this.details,
  });

  bool get available => subject == null;
}

class RoomBooking {
  final FacultyRoom room;
  final DateTime date;
  final int start;
  final int end;
  final String block;
  final String purpose;
  final int participants;

  const RoomBooking({
    required this.room,
    required this.date,
    required this.start,
    required this.end,
    required this.block,
    required this.purpose,
    required this.participants,
  });
}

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

  final _formKey = GlobalKey<FormState>();

 late String _page;

@override
void initState() {
  super.initState();
  _page = widget.initialPage;
}
  String _search = '';

  int _selectedFloor = 1;
  int _selectedDay = 0;

  FacultyRoom? _selectedRoom;

  String _selectedBlock = 'CS 3103';
  String _purpose = 'Make-up class';

  DateTime _bookingDate = DateTime(2026, 12, 7);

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

  final List<FacultyRoom> _rooms = [
    for (int i = 101; i <= 106; i++)
      FacultyRoom('ROOM $i', 1, 50, 'Lecture Room'),

    const FacultyRoom('ROOM 201', 2, 50, 'Lecture Room'),
    const FacultyRoom('ROOM 202', 2, 50, 'Lecture Room'),

    for (int i = 1; i <= 6; i++)
      FacultyRoom('LAB $i', 3, 40, 'Laboratory'),

    const FacultyRoom('ROOM 401', 4, 50, 'Lecture Room'),
    const FacultyRoom('Physics Lab', 4, 40, 'Laboratory'),
    const FacultyRoom('SMART Room', 4, 50, 'Facility'),
    const FacultyRoom('EDL', 4, 50, 'Facility'),
    const FacultyRoom('ITL', 4, 50, 'Facility'),

    for (int i = 501; i <= 506; i++)
      FacultyRoom('ROOM $i', 5, 50, 'Lecture Room'),
  ];

  // Temporary frontend booking storage.
  static final List<RoomBooking> _bookings = [];

  @override
  void dispose() {
    _searchController.dispose();
    _participantsController.dispose();
    super.dispose();
  }

  String _floorName(int floor) {
    const names = [
      '', '1st Floor', '2nd Floor',
      '3rd Floor', '4th Floor', '5th Floor',
    ];

    return names[floor];
  }

  String _time(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:'
        '${minute.toString().padLeft(2, '0')} $period';
  }

  String _dateText(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${_days[date.weekday - 1]} '
        '${months[date.month - 1]} ${date.day}';
  }

  bool _sameDate(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  bool _overlaps(
    int start,
    int end,
    int otherStart,
    int otherEnd,
  ) {
    return start < otherEnd && end > otherStart;
  }

  // Sample fixed classes from the Figma.
  List<RoomSlot> _fixedClasses(
    FacultyRoom room,
    DateTime date,
  ) {
    if (room.name == 'ROOM 401' &&
        _sameDate(date, DateTime(2026, 12, 7))) {
      return const [
        RoomSlot(
          480, 570,
          subject: 'IT 331 - Application Development',
          details: 'IT 3-A · Prof. Santos',
        ),
        RoomSlot(
          570, 600,
          subject: 'IT 321 - Human-computer Interaction',
          details: 'IT 3-B · Prof. Santos',
        ),
        RoomSlot(
          600, 690,
          subject: 'GEd - The Contemporary World',
          details: 'IT 1-B · Prof. Reyes',
        ),
        RoomSlot(
          900, 990,
          subject: 'GEd - The Contemporary World',
          details: 'CS 2-A · Prof. Lim',
        ),
      ];
    }

    return [];
  }

  // Combine fixed classes and confirmed demo bookings.
  List<RoomSlot> _roomSlots(
    FacultyRoom room,
    DateTime date,
  ) {
    final occupied = [
      ..._fixedClasses(room, date),

      for (final booking in _bookings)
        if (booking.room.name == room.name &&
            _sameDate(booking.date, date))
          RoomSlot(
            booking.start,
            booking.end,
            subject: booking.purpose,
            details: '${booking.block} · Booked',
          ),
    ];

    final boundaries = <int>{
      420, 480, 570, 600, 690,
      780, 900, 990, 1080,
    };

    for (final slot in occupied) {
      boundaries.add(slot.start);
      boundaries.add(slot.end);
    }

    final times = boundaries.toList()..sort();
    final result = <RoomSlot>[];

    for (int i = 0; i < times.length - 1; i++) {
      final start = times[i];
      final end = times[i + 1];

      RoomSlot? match;

      for (final slot in occupied) {
        if (_overlaps(start, end, slot.start, slot.end)) {
          match = slot;
          break;
        }
      }

      result.add(
        RoomSlot(
          start,
          end,
          subject: match?.subject,
          details: match?.details,
        ),
      );
    }

    return result;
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
    VoidCallback onTap, {
    bool outlined = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        onPressed: onTap,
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
        child: Text(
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

  Widget _card({
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? status,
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
                      color: lightGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: _style(10, color: green),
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

  // ROOM AVAILABILITY PAGE
  Widget _roomsPage() {
    final query = _search.toUpperCase().trim();

    final visibleRooms = _rooms.where((room) {
      final floorMatches = _selectedFloor == 0 ||
          room.floor == _selectedFloor;

      final searchMatches = query.isEmpty ||
          room.name.toUpperCase().contains(query) ||
          room.displayName.toUpperCase().contains(query);

      return floorMatches && searchMatches;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title('Room', 'Availability', size: 43),

        const SizedBox(height: 10),

        Text(
          'All rooms. Tap a room to see its full schedule.',
          style: _style(12),
        ),

        const SizedBox(height: 18),

        Text('Search room', style: _style(11)),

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

        const SizedBox(height: 30),

        if (visibleRooms.isEmpty)
          Center(
            child: Text(
              'No matching rooms found.',
              style: _style(13),
            ),
          )
        else
          for (final room in visibleRooms)
            _card(
              title: room.name,
              subtitle:
                  '${_floorName(room.floor)} · '
                  '${room.capacity} students',
              onTap: () {
                FocusScope.of(context).unfocus();

                setState(() {
                  _selectedRoom = room;
                  _selectedDay = 0;
                  _page = 'schedule';
                });
              },
            ),
      ],
    );
  }

  // DATE SELECTOR
  Widget _dateSelector() {
    return Row(
      children: [
        for (int i = 0; i < 7; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedDay = i;
                });
              },
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: _selectedDay == i
                      ? darkBlue
                      : Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: header),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _days[i],
                      style: _style(
                        10,
                        color: _selectedDay == i
                            ? Colors.white
                            : darkBlue,
                        weight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${7 + i}',
                      style: _style(
                        11,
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

          if (i < 6)
            const SizedBox(width: 8),
        ],
      ],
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
    RoomSlot slot,
    DateTime date,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 69,
            child: Text(
              '${_time(slot.start)}–\n${_time(slot.end)}',
              style: _style(
                10,
                weight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: slot.available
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
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: header,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          slot.subject!,
                          style: _style(
                            12,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          slot.details ?? '',
                          style: _style(10, color: primary),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ROOM SCHEDULE PAGE
  Widget _schedulePage() {
    final room = _selectedRoom!;
    final date = DateTime(2026, 12, 7 + _selectedDay);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title(
          room.displayName,
          'Room Schedule',
          size: 39,
        ),

        const SizedBox(height: 12),

        Text(
          '${room.type} · ${_floorName(room.floor)} · '
          '${room.capacity} students',
          style: _style(11),
        ),

        const SizedBox(height: 16),

        _dateSelector(),

        const SizedBox(height: 18),

        Text(
          '${_fullDays[_selectedDay].toUpperCase()}, '
          'DEC ${7 + _selectedDay}',
          style: _style(
            14,
            weight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            _legend(
              'Fixed class',
              const Color(0xFFD9EAF1),
              header,
            ),
            const SizedBox(width: 10),
            _legend(
              'Available',
              lightGreen,
              green,
            ),
          ],
        ),

        const SizedBox(height: 12),

        for (final slot in _roomSlots(room, date))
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
    RoomSlot slot,
    DateTime date,
  ) {
    _showPopup(
      title: 'Available',
      subtitle: _selectedRoom!.displayName,
      message:
          '${_dateText(date)}, '
          '${_time(slot.start)}–${_time(slot.end)}\n'
          'No class and no reported issue. Urgent bookings '
          'of free rooms are confirmed right away.',
      actionText: 'Book this slot',
      onAction: () {
        setState(() {
          _bookingDate = date;
          _start = slot.start;
          _end = slot.end;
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
    final date = await showDatePicker(
      context: context,
      initialDate: _bookingDate,
      firstDate: DateTime(2026, 12, 7),
      lastDate: DateTime(2026, 12, 13),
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
    final room = _selectedRoom!;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Urgent', 'Booking', size: 51),

          const SizedBox(height: 25),

          _formField(
            'Room',
            _dropdown<FacultyRoom>(
              value: room,
              items: _rooms.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item.displayName),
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

          _formField(
            'Year and Block Section',
            _dropdown<String>(
              value: _selectedBlock,
              items: [
                'CS 3103',
                'CS 3101',
                'IT 3201',
                'IT 3-A',
                'IT 3-B',
                'CS 2-A',
              ].map((block) {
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
              items: [
                'Make-up class',
                'Special class',
                'Meeting',
                'Examination',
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
                'Check and book',
                _checkAndBook,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BOOKING CONFLICT VALIDATION
  void _checkAndBook() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final room = _selectedRoom!;

    if (_end <= _start ||
        _start < 420 ||
        _end > 1080) {
      _showPopup(
        title: 'Invalid time',
        subtitle: room.displayName,
        message:
            'Select a valid start and end time '
            'between 7:00 AM and 6:00 PM.',
        error: true,
      );
      return;
    }

    // Check against existing fixed classes.
    for (final slot in _fixedClasses(room, _bookingDate)) {
      if (_overlaps(
        _start,
        _end,
        slot.start,
        slot.end,
      )) {
        _showConflict(
          'Occupied ${_time(slot.start)}–'
          '${_time(slot.end)} by ${slot.subject}. '
          'Choose another time or room.',
        );
        return;
      }
    }

    // Prevent duplicate and overlapping bookings.
    for (final booking in _bookings) {
      if (booking.room.name == room.name &&
          _sameDate(booking.date, _bookingDate) &&
          _overlaps(
            _start,
            _end,
            booking.start,
            booking.end,
          )) {
        _showConflict(
          'This room already has a booking from '
          '${_time(booking.start)} to '
          '${_time(booking.end)}. '
          'Choose another time or room.',
        );
        return;
      }
    }

    final booking = RoomBooking(
      room: room,
      date: _bookingDate,
      start: _start,
      end: _end,
      block: _selectedBlock,
      purpose: _purpose,
      participants: int.parse(
        _participantsController.text.trim(),
      ),
    );

    setState(() {
      _bookings.add(booking);
    });

    _showBookingDetails(
      booking,
      successfulBooking: true,
    );
  }

  void _showConflict(String message) {
    _showPopup(
      title: 'Room not available',
      subtitle: _selectedRoom!.displayName,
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

  // BOOKING CONFIRMATION AND DETAILS
  void _showBookingDetails(
    RoomBooking booking, {
    bool successfulBooking = false,
  }) {
    _showPopup(
      title: 'Room booked',
      subtitle: booking.room.displayName,
      message:
          '${_dateText(booking.date)}, '
          '${_time(booking.start)}–'
          '${_time(booking.end)}. '
          'No conflict or issue found.\n'
          'Your booking has been recorded (demo).',
      actionText:
          successfulBooking ? 'View my bookings' : null,
      onAction: () {
        setState(() {
          _page = 'bookings';
        });
      },
    );
  }

  // MY BOOKINGS PAGE
  Widget _bookingsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title('My', 'Bookings', size: 56),

        const SizedBox(height: 22),

        _pill('All', true, () {}),

        const SizedBox(height: 12),

        if (_bookings.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 150),
            child: Center(
              child: Column(
                children: [
                  Text(
                    'No bookings yet',
                    style: _style(
                      18,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your room bookings will appear here.',
                    style: _style(12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          for (final booking in _bookings.reversed)
            _card(
              title:
                  '${booking.room.displayName} · '
                  '${_dateText(booking.date)}',
              subtitle:
                  '${_time(booking.start)}–'
                  '${_time(booking.end)} · '
                  '${booking.purpose}',
              status: 'Booked',
              onTap: () {
                _showBookingDetails(booking);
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

    setState(() {
      if (_page == 'booking') {
        _selectedDay = _bookingDate.day - 7;
        _page = 'schedule';
      } else {
        _page = 'rooms';
      }
    });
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

  @override
  Widget build(BuildContext context) {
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
