import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/class_session.dart';
import '../models/reservation.dart';
import 'supabase_config.dart';

/// Handles reservation conflict checks, submissions, tracking, and admin decisions.
class ReservationService {
  ReservationService._();

  static final ReservationService instance = ReservationService._();

  static const _userSelect =
      '*, rooms(code), decider:profiles!reservations_decided_by_fkey(full_name)';

  static const _adminSelect =
      '*, rooms(code), requester:profiles!reservations_requester_id_fkey(full_name, role), decider:profiles!reservations_decided_by_fkey(full_name)';

  SupabaseClient get _client {
    if (!SupabaseConfig.isInitialized) {
      throw StateError(
        'Supabase is not configured. Run with '
        '--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...',
      );
    }
    return Supabase.instance.client;
  }

  Future<List<BusySlot>> checkConflicts({
    required String roomId,
    required DateTime date,
    required int startMinute,
    required int endMinute,
  }) async {
    if (startMinute < 0 || endMinute > 1440 || endMinute <= startMinute) {
      throw ArgumentError('End time must be after start time.');
    }

    final rows = await _client.rpc(
      'check_room_conflicts',
      params: {
        'p_room_id': roomId,
        'p_date': Reservation.formatDateParam(date),
        'p_start_minute': startMinute,
        'p_end_minute': endMinute,
      },
    ) as List<dynamic>;

    return rows
        .cast<Map<String, dynamic>>()
        .map(BusySlot.fromConflictRpc)
        .toList();
  }

  Future<Reservation> submitReservation({
    required String roomId,
    required DateTime date,
    required int startMinute,
    required int endMinute,
    required int participants,
    required String purpose,
    String? block,
  }) async {
    if (startMinute < 0 || endMinute > 1440 || endMinute <= startMinute) {
      throw ArgumentError('End time must be after start time.');
    }
    if (participants <= 0) {
      throw ArgumentError('Participants must be greater than zero.');
    }
    final cleanPurpose = purpose.trim();
    if (cleanPurpose.isEmpty) {
      throw ArgumentError('Purpose is required.');
    }

    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('You must be signed in to submit a reservation.');
    }

    final cleanBlock = block?.trim();
    final inserted = await _client
        .from('reservations')
        .insert({
          'room_id': roomId,
          'requester_id': user.id,
          'reservation_date': Reservation.formatDateParam(date),
          'start_minute': startMinute,
          'end_minute': endMinute,
          'participants': participants,
          'purpose': cleanPurpose,
          'block': (cleanBlock == null || cleanBlock.isEmpty) ? null : cleanBlock,
          'status': 'pending',
        })
        .select('*, rooms(code)')
        .single();

    return Reservation.fromJson(inserted);
  }

  Future<List<Reservation>> getMyReservations() async {
    final user = _client.auth.currentUser;
    if (user == null) return const [];

    final rows = await _client
        .from('reservations')
        .select(_userSelect)
        .eq('requester_id', user.id)
        .order('created_at', ascending: false);

    return rows.map<Reservation>(Reservation.fromJson).toList();
  }

  /// Watches the current user's reservations and enriches changes with room/decider info.
  Stream<List<Reservation>> watchMyReservations() {
    final user = _client.auth.currentUser;
    if (user == null) {
      return Stream.value(const []);
    }

    return _client
        .from('reservations')
        .stream(primaryKey: ['id'])
        .eq('requester_id', user.id)
        .order('created_at', ascending: false)
        .asyncMap((_) => getMyReservations());
  }

  Future<List<Reservation>> getAllReservations({String? status}) async {
    var query = _client.from('reservations').select(_adminSelect);
    if (status != null && status.isNotEmpty) {
      query = query.eq('status', status);
    }

    final rows = await query.order('created_at', ascending: false);
    return rows.map<Reservation>(Reservation.fromJson).toList();
  }

  Future<Reservation> decideReservation({
    required String reservationId,
    required String status,
    String? note,
  }) async {
    if (status != 'approved' && status != 'rejected') {
      throw ArgumentError("Decision status must be 'approved' or 'rejected'.");
    }

    final cleanNote = note?.trim();
    final dynamic result = await _client.rpc(
      'decide_reservation',
      params: {
        'p_reservation_id': reservationId,
        'p_status': status,
        'p_note': (cleanNote == null || cleanNote.isEmpty) ? null : cleanNote,
      },
    );

    final row = result is List
        ? result.first as Map<String, dynamic>
        : result as Map<String, dynamic>;
    return Reservation.fromJson(row);
  }
}
