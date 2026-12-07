import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/class_session.dart';
import '../models/reservation.dart';
import '../models/room.dart';
import 'supabase_config.dart';

/// Reads and manages CICS rooms, recurring class schedules, and room availability.
class RoomService {
  RoomService._();

  static final RoomService instance = RoomService._();

  SupabaseClient get _client {
    if (!SupabaseConfig.isInitialized) {
      throw StateError(
        'Supabase is not configured. Run with '
        '--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...',
      );
    }
    return Supabase.instance.client;
  }

  Future<List<Room>> getRooms({bool activeOnly = true}) async {
    var query = _client.from('rooms').select();
    if (activeOnly) {
      query = query.eq('is_active', true);
    }
    final rows = await query.order('floor', ascending: true).order('code', ascending: true);
    return rows.map<Room>(Room.fromJson).toList();
  }

  Future<List<ClassSession>> getSchedulesForRoom(
    String roomId, {
    int? dayOfWeek,
  }) async {
    var query = _client
        .from('class_schedules')
        .select('*, rooms(code)')
        .eq('room_id', roomId);

    if (dayOfWeek != null) {
      query = query.eq('day_of_week', dayOfWeek);
    }

    final rows = await query
        .order('day_of_week', ascending: true)
        .order('start_minute', ascending: true);
    return rows.map<ClassSession>(ClassSession.fromJson).toList();
  }

  Future<List<ClassSession>> getSchedulesForBlock(
    String block, {
    int? dayOfWeek,
  }) async {
    var query = _client
        .from('class_schedules')
        .select('*, rooms(code)')
        .eq('block', block.trim());

    if (dayOfWeek != null) {
      query = query.eq('day_of_week', dayOfWeek);
    }

    final rows = await query
        .order('day_of_week', ascending: true)
        .order('start_minute', ascending: true);
    return rows.map<ClassSession>(ClassSession.fromJson).toList();
  }

  Future<List<ClassSession>> getAllSchedules() async {
    final rows = await _client
        .from('class_schedules')
        .select('*, rooms(code)')
        .order('day_of_week', ascending: true)
        .order('start_minute', ascending: true);
    return rows.map<ClassSession>(ClassSession.fromJson).toList();
  }

  /// Combines recurring classes and approved reservations for [roomId] on [date].
  Future<List<BusySlot>> getRoomBusySlots(String roomId, DateTime date) async {
    final dayOfWeek = date.weekday - 1;
    final dateParam = Reservation.formatDateParam(date);

    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      getSchedulesForRoom(roomId, dayOfWeek: dayOfWeek),
      _client
          .rpc(
            'get_room_busy_slots',
            params: {
              'p_room_id': roomId,
              'p_date': dateParam,
            },
          )
          .then<dynamic>((value) => value),
    ]);

    final classes = results[0] as List<ClassSession>;
    final rpcRows = (results[1] as List<dynamic>)
        .cast<Map<String, dynamic>>();

    final combined = <BusySlot>[
      ...classes.map(BusySlot.fromClassSession),
      ...rpcRows.map(BusySlot.fromBusySlotRpc),
    ]..sort((a, b) => a.startMinute.compareTo(b.startMinute));

    return combined;
  }

  Future<List<DayTimeSlot>> getRoomTimeline(
    String roomId,
    DateTime date,
  ) async {
    final busySlots = await getRoomBusySlots(roomId, date);
    return buildDayTimeline(busySlots);
  }

  // Admin CRUD: Rooms
  Future<Room> createRoom(Room room) async {
    final row = await _client
        .from('rooms')
        .insert(room.toWriteJson())
        .select()
        .single();
    return Room.fromJson(row);
  }

  Future<Room> updateRoom(Room room) async {
    final row = await _client
        .from('rooms')
        .update(room.toWriteJson())
        .eq('id', room.id)
        .select()
        .single();
    return Room.fromJson(row);
  }

  Future<void> deleteRoom(String roomId) async {
    await _client.from('rooms').delete().eq('id', roomId);
  }

  // Admin CRUD: Class Schedules
  Future<ClassSession> createClassSchedule(ClassSession session) async {
    final row = await _client
        .from('class_schedules')
        .insert(session.toWriteJson())
        .select('*, rooms(code)')
        .single();
    return ClassSession.fromJson(row);
  }

  Future<ClassSession> updateClassSchedule(ClassSession session) async {
    final row = await _client
        .from('class_schedules')
        .update(session.toWriteJson())
        .eq('id', session.id)
        .select('*, rooms(code)')
        .single();
    return ClassSession.fromJson(row);
  }

  Future<void> deleteClassSchedule(String scheduleId) async {
    await _client.from('class_schedules').delete().eq('id', scheduleId);
  }
}
