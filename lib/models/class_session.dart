/// Represents a recurring class schedule row in `public.class_schedules`.
class ClassSession {
  final String id;
  final String roomId;
  final String? roomCode;
  final String subject;
  final String instructor;
  final String block;
  final int dayOfWeek;
  final int startMinute;
  final int endMinute;

  const ClassSession({
    required this.id,
    required this.roomId,
    this.roomCode,
    required this.subject,
    required this.instructor,
    required this.block,
    required this.dayOfWeek,
    required this.startMinute,
    required this.endMinute,
  });

  factory ClassSession.fromJson(Map<String, dynamic> json) {
    final roomJoin = json['rooms'];
    final joinedCode =
        roomJoin is Map<String, dynamic> ? roomJoin['code']?.toString() : null;

    return ClassSession(
      id: (json['id'] ?? '').toString(),
      roomId: (json['room_id'] ?? '').toString(),
      roomCode: joinedCode,
      subject: (json['subject'] ?? '').toString(),
      instructor: (json['instructor'] ?? '').toString(),
      block: (json['block'] ?? '').toString(),
      dayOfWeek: (json['day_of_week'] as num?)?.toInt() ?? 0,
      startMinute: (json['start_minute'] as num?)?.toInt() ?? 0,
      endMinute: (json['end_minute'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toWriteJson() {
    return {
      'room_id': roomId,
      'subject': subject.trim(),
      'instructor': instructor.trim(),
      'block': block.trim(),
      'day_of_week': dayOfWeek,
      'start_minute': startMinute,
      'end_minute': endMinute,
    };
  }
}

/// Represents a busy interval from a recurring class or an approved reservation.
class BusySlot {
  final String source;
  final String label;
  final String details;
  final int startMinute;
  final int endMinute;

  const BusySlot({
    required this.source,
    required this.label,
    required this.details,
    required this.startMinute,
    required this.endMinute,
  });

  factory BusySlot.fromClassSession(ClassSession session) {
    return BusySlot(
      source: 'class_schedule',
      label: session.subject,
      details: '${session.block} · ${session.instructor}',
      startMinute: session.startMinute,
      endMinute: session.endMinute,
    );
  }

  factory BusySlot.fromBusySlotRpc(Map<String, dynamic> json) {
    final block = json['block']?.toString().trim() ?? '';
    return BusySlot(
      source: 'reservation',
      label: (json['purpose'] ?? 'Reserved').toString(),
      details: block.isNotEmpty ? '$block · Approved' : 'Approved reservation',
      startMinute: (json['start_minute'] as num?)?.toInt() ?? 0,
      endMinute: (json['end_minute'] as num?)?.toInt() ?? 0,
    );
  }

  factory BusySlot.fromConflictRpc(Map<String, dynamic> json) {
    final source = (json['conflict_source'] ?? '').toString();
    return BusySlot(
      source: source,
      label: (json['label'] ?? '').toString(),
      details: source == 'class_schedule'
          ? 'Recurring class'
          : 'Approved reservation',
      startMinute: (json['start_minute'] as num?)?.toInt() ?? 0,
      endMinute: (json['end_minute'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Represents either a free gap or an occupied slot in a room's daily timeline.
class DayTimeSlot {
  final int startMinute;
  final int endMinute;
  final BusySlot? occupied;

  const DayTimeSlot({
    required this.startMinute,
    required this.endMinute,
    this.occupied,
  });

  bool get isAvailable => occupied == null;
}

/// Merges busy intervals into a sorted day timeline over `[dayStartMinute, dayEndMinute)`.
List<DayTimeSlot> buildDayTimeline(
  List<BusySlot> busySlots, {
  int dayStartMinute = 420,
  int dayEndMinute = 1080,
}) {
  if (dayEndMinute <= dayStartMinute) return const [];

  final clamped = busySlots
      .where(
        (slot) =>
            slot.endMinute > dayStartMinute && slot.startMinute < dayEndMinute,
      )
      .map(
        (slot) => BusySlot(
          source: slot.source,
          label: slot.label,
          details: slot.details,
          startMinute: slot.startMinute < dayStartMinute
              ? dayStartMinute
              : slot.startMinute,
          endMinute:
              slot.endMinute > dayEndMinute ? dayEndMinute : slot.endMinute,
        ),
      )
      .where((slot) => slot.endMinute > slot.startMinute)
      .toList()
    ..sort((a, b) {
      final byStart = a.startMinute.compareTo(b.startMinute);
      return byStart != 0 ? byStart : a.endMinute.compareTo(b.endMinute);
    });

  final timeline = <DayTimeSlot>[];
  var cursor = dayStartMinute;

  for (final slot in clamped) {
    if (slot.startMinute > cursor) {
      timeline.add(
        DayTimeSlot(startMinute: cursor, endMinute: slot.startMinute),
      );
    }

    final effectiveStart = slot.startMinute < cursor ? cursor : slot.startMinute;
    if (slot.endMinute > effectiveStart) {
      timeline.add(
        DayTimeSlot(
          startMinute: effectiveStart,
          endMinute: slot.endMinute,
          occupied: slot,
        ),
      );
      cursor = slot.endMinute;
    }
  }

  if (cursor < dayEndMinute) {
    timeline.add(
      DayTimeSlot(startMinute: cursor, endMinute: dayEndMinute),
    );
  }

  return timeline;
}

/// Formats minutes from midnight (e.g. `480` -> `8:00 AM`).
String formatMinuteOfDay(int minutes) {
  final clamped = minutes.clamp(0, 1440);
  final hour24 = clamped ~/ 60;
  final minute = clamped % 60;
  final period = hour24 >= 12 && hour24 < 24 ? 'PM' : 'AM';
  final displayHour = hour24 % 12 == 0 ? 12 : hour24 % 12;
  return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
}

/// Formats a start–end minute range (e.g. `8:00–9:30 AM` or `11:00 AM–1:00 PM`).
String formatMinuteRange(int startMinute, int endMinute) {
  final startHour24 = startMinute.clamp(0, 1440) ~/ 60;
  final endHour24 = endMinute.clamp(0, 1440) ~/ 60;
  final startPeriod = startHour24 >= 12 && startHour24 < 24 ? 'PM' : 'AM';
  final endPeriod = endHour24 >= 12 && endHour24 < 24 ? 'PM' : 'AM';

  if (startPeriod == endPeriod) {
    final startHour = startHour24 % 12 == 0 ? 12 : startHour24 % 12;
    final startMin = (startMinute.clamp(0, 1440) % 60).toString().padLeft(2, '0');
    return '$startHour:$startMin–${formatMinuteOfDay(endMinute)}';
  }

  return '${formatMinuteOfDay(startMinute)}–${formatMinuteOfDay(endMinute)}';
}
