
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FloorMapScreen extends StatefulWidget {
  const FloorMapScreen({super.key});

  @override
  State<FloorMapScreen> createState() => _FloorMapScreenState();
}

class _FloorMapScreenState extends State<FloorMapScreen> {
  static const Color primary = Color(0xFF2B6D86);
  static const Color darkBlue = Color(0xFF17485F);
  static const Color header = Color(0xFF4385A0);
  static const Color roomColor = Color(0xFFE8F5FA);

  final TextEditingController _searchController =
      TextEditingController();

  int _selectedFloor = 1;
  String _searchQuery = '';
  String? _selectedRoom;

  // FLOOR MAP DATA
  final Map<int, List<String>> _floors = {
    1: [
      'ROOM 106',
      'ROOM 105',
      'ROOM 104',
      'ROOM 103',
      'ROOM 102',
      'ROOM 101',
    ],
    2: [
      "Dean's Office",
      'CICS Faculty',
      'Consultation Office',
      'CICS Student Services',
      'CPE Faculty',
      'ROOM 202',
      'ROOM 201',
    ],
    3: [
      'LAB 6',
      'LAB 5',
      'LAB 4',
      'LAB 3',
      'LAB 2',
      'LAB 1',
    ],
    4: [
      'ITL',
      'Tech Lab',
      'EDL',
      'SMART',
      'Physics Lab',
      'ROOM 401',
    ],
    5: [
      'ROOM 506',
      'ROOM 505',
      'ROOM 504',
      'ROOM 503',
      'ROOM 502',
      'ROOM 501',
    ],
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // SEARCH ROOM
  String _normalize(String value) {
    return value
        .toUpperCase()
        .replaceAll('CICS ', '')
        .replaceAll('ROOM ', '')
        .trim();
  }

  bool _matchesSearch(String room) {
  final query = _normalize(_searchQuery);
  final roomName = _normalize(room);

  if (query.isEmpty) return false;

  if (RegExp(r'^\d+$').hasMatch(query)) {
    return room.startsWith('ROOM') &&
        roomName.startsWith(query);
  }

  return roomName.contains(query);
}

  void _searchRoom(String value) {
    setState(() {
      _searchQuery = value;
      _selectedRoom = null;

      if (value.trim().isEmpty) return;

      for (final entry in _floors.entries) {
        if (entry.value.any(_matchesSearch)) {
          _selectedFloor = entry.key;
          break;
        }
      }
    });
  }

  // FLOOR BUTTON
  Widget _floorButton(int floor) {
    final bool selected = _selectedFloor == floor;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFloor = floor;
          _selectedRoom = null;
          _searchQuery = '';
          _searchController.clear();
        });

        FocusScope.of(context).unfocus();
      },
      child: Container(
        width: 40,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? darkBlue : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: header),
        ),
        child: Text(
          '${floor}F',
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : darkBlue,
          ),
        ),
      ),
    );
  }

  // ROOM TYPE
  String _roomType(String room) {
    if (room.startsWith('ROOM')) {
      return 'Lecture Room';
    }

    if (room.toUpperCase().contains('LAB')) {
      return 'Laboratory';
    }

    if (room.contains('Office') ||
        room.contains('Faculty') ||
        room.contains('Services')) {
      return 'Office';
    }

    return 'Facility';
  }

  String _floorName(int floor) {
    const names = {
      1: '1st Floor',
      2: '2nd Floor',
      3: '3rd Floor',
      4: '4th Floor',
      5: '5th Floor',
    };

    return names[floor] ?? '';
  }

  // ROOM DETAILS POP-UP
  void _showRoomDetails(String room) {
    FocusScope.of(context).unfocus();

    setState(() {
      _selectedRoom = room;
    });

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
                  room,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                Text(
                  _roomType(room),
                  style: GoogleFonts.poppins(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  room == 'ROOM 401'
                      ? '50 students capacity'
                      : 'Capacity: To be confirmed',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  _floorName(_selectedFloor),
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

  // ROOM BOX
  Widget _roomBox(String room, double height) {
    final bool highlighted =
        _selectedRoom == room || _matchesSearch(room);

    return GestureDetector(
      onTap: () {
        _showRoomDetails(room);
      },
      child: Container(
        width: 108,
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: highlighted ? primary : roomColor,
          border: Border.all(
            color: header,
            width: 1,
          ),
        ),
        child: Text(
          room,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: highlighted
                ? Colors.white
                : darkBlue,
          ),
        ),
      ),
    );
  }

  // ROOM HEIGHTS BASED ON FLOOR DESIGN
  List<double> _roomHeights() {
    if (_selectedFloor == 2) {
      return [48, 57, 36, 50, 48, 52, 52];
    }

    if (_selectedFloor == 4) {
      return [80, 36, 58, 58, 58, 58];
    }

    return [58, 58, 58, 58, 58, 58];
  }

  // FLOOR MAP LAYOUT
  Widget _buildFloorMap() {
    final rooms = _floors[_selectedFloor]!;
    final heights = _roomHeights();

    const double gap = 6;

    final double totalHeight =
        heights.fold<double>(
          0,
          (sum, height) => sum + height,
        ) +
        (rooms.length - 1) * gap;

    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              for (int i = 0; i < rooms.length; i++) ...[
                _roomBox(rooms[i], heights[i]),

                if (i < rooms.length - 1)
                  const SizedBox(height: gap),
              ],
            ],
          ),

          const SizedBox(width: 10),

          Container(
            width: 108,
            height: totalHeight,
            alignment: Alignment.center,
            color: const Color(0xFF91AEB6),
            child: Text(
              'Corridor',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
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
                      'Floor Map',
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
                        'Floor Map',
                        style: GoogleFonts.poppins(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: primary,
                          height: 1.05,
                        ),
                      ),

                      Text(
                        'Location',
                        style: GoogleFonts.poppins(
                          fontSize: 64,
                          fontWeight: FontWeight.w800,
                          color: darkBlue,
                          height: 1.05,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // SEARCH ROOM
                      Text(
                        'Search room',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: darkBlue,
                        ),
                      ),

                      const SizedBox(height: 3),

                      SizedBox(
                        height: 47,
                        child: TextField(
                          controller: _searchController,
                          onChanged: _searchRoom,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: darkBlue,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding:
                                const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            enabledBorder:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: header,
                              ),
                            ),
                            focusedBorder:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // FLOOR SELECTION
                      Row(
                        children: [
                          for (int floor = 1;
                              floor <= 5;
                              floor++) ...[
                            _floorButton(floor),

                            if (floor < 5)
                              const SizedBox(width: 10),
                          ],
                        ],
                      ),

                      if (_searchQuery.trim().isNotEmpty &&
                          !_floors.values.any(
                            (rooms) =>
                                rooms.any(_matchesSearch),
                          )) ...[
                        const SizedBox(height: 12),

                        Text(
                          'No matching room found.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFFB42318),
                          ),
                        ),
                      ],

                      const SizedBox(height: 42),

                      // FLOOR MAP
                      _buildFloorMap(),

                      const SizedBox(height: 30),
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
