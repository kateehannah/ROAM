/// Represents an academic facility in `public.rooms`.
class Room {
  final String id;
  final String code;
  final int floor;
  final int capacity;
  final String roomType;
  final List<String> equipment;
  final bool isActive;

  const Room({
    required this.id,
    required this.code,
    required this.floor,
    required this.capacity,
    required this.roomType,
    this.equipment = const [],
    this.isActive = true,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    final rawEquipment = json['equipment'];
    final parsedEquipment = rawEquipment is List
        ? rawEquipment.map((item) => item.toString()).toList()
        : const <String>[];

    return Room(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString(),
      floor: (json['floor'] as num?)?.toInt() ?? 1,
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      roomType: (json['room_type'] ?? 'Lecture Room').toString(),
      equipment: parsedEquipment,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toWriteJson() {
    return {
      'code': code.trim(),
      'floor': floor,
      'capacity': capacity,
      'room_type': roomType.trim(),
      'equipment': equipment,
      'is_active': isActive,
    };
  }

  String get floorLabel {
    switch (floor) {
      case 1:
        return '1st Floor';
      case 2:
        return '2nd Floor';
      case 3:
        return '3rd Floor';
      case 4:
        return '4th Floor';
      case 5:
        return '5th Floor';
      default:
        return 'Floor $floor';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Room && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
