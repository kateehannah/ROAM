import 'package:flutter_test/flutter_test.dart';
import 'package:roam/models/class_session.dart';
import 'package:roam/models/reservation.dart';
import 'package:roam/models/room.dart';
import 'package:roam/services/reservation_service.dart';
import 'package:roam/services/room_service.dart';

void main() {
  group('Room model', () {
    test('fromJson, toWriteJson, and floorLabel parse cleanly', () {
      final room = Room.fromJson({
        'id': 'room-1',
        'code': 'LAB 3',
        'floor': 3,
        'capacity': 40,
        'room_type': 'Laboratory',
        'equipment': ['40 Desktop PCs', 'Projector'],
        'is_active': true,
      });

      expect(room.id, 'room-1');
      expect(room.code, 'LAB 3');
      expect(room.floor, 3);
      expect(room.capacity, 40);
      expect(room.roomType, 'Laboratory');
      expect(room.equipment, ['40 Desktop PCs', 'Projector']);
      expect(room.isActive, isTrue);
      expect(room.floorLabel, '3rd Floor');

      final writeJson = room.toWriteJson();
      expect(writeJson.containsKey('id'), isFalse);
      expect(writeJson['code'], 'LAB 3');
      expect(writeJson['room_type'], 'Laboratory');
      expect(writeJson['equipment'], ['40 Desktop PCs', 'Projector']);
    });

    test('equality and hashCode compare by id', () {
      const a = Room(
        id: 'room-1',
        code: 'LAB 1',
        floor: 3,
        capacity: 40,
        roomType: 'Laboratory',
      );
      const b = Room(
        id: 'room-1',
        code: 'LAB 1 Updated',
        floor: 3,
        capacity: 45,
        roomType: 'Laboratory',
      );
      const c = Room(
        id: 'room-2',
        code: 'LAB 1',
        floor: 3,
        capacity: 40,
        roomType: 'Laboratory',
      );

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });
  });

  group('ClassSession & buildDayTimeline', () {
    test('fromJson handles optional rooms join and toWriteJson omits id', () {
      final joined = ClassSession.fromJson({
        'id': 'sched-1',
        'room_id': 'room-401',
        'rooms': {'code': 'CICS 401'},
        'subject': 'IT 331 – Application Development',
        'instructor': 'John Glenn Manalo',
        'block': 'CS 3103',
        'day_of_week': 0,
        'start_minute': 480,
        'end_minute': 570,
      });

      expect(joined.roomCode, 'CICS 401');
      expect(joined.startMinute, 480);
      expect(joined.endMinute, 570);
      expect(joined.toWriteJson().containsKey('id'), isFalse);
      expect(joined.toWriteJson()['room_id'], 'room-401');

      final plain = ClassSession.fromJson({
        'id': 'sched-2',
        'room_id': 'room-101',
        'subject': 'Algorithms',
        'instructor': 'Prof. Santos',
        'block': 'CS 3101',
        'day_of_week': 3,
        'start_minute': 600,
        'end_minute': 720,
      });
      expect(plain.roomCode, isNull);
    });

    test('buildDayTimeline handles empty day, single slot, and unsorted adjacent slots', () {
      final emptyDay = buildDayTimeline(const []);
      expect(emptyDay.length, 1);
      expect(emptyDay.first.isAvailable, isTrue);
      expect(emptyDay.first.startMinute, 420);
      expect(emptyDay.first.endMinute, 1080);

      const s1 = BusySlot(
        source: 'class_schedule',
        label: 'IT 331',
        details: 'CS 3103 · Manalo',
        startMinute: 480,
        endMinute: 570,
      );
      const s2 = BusySlot(
        source: 'reservation',
        label: 'Make-up class',
        details: 'CS 3101 · Approved',
        startMinute: 570,
        endMinute: 600,
      );

      // Pass unsorted to verify sorting & adjacent interval merging.
      final timeline = buildDayTimeline([s2, s1]);
      expect(timeline.length, 4);

      expect(timeline[0].isAvailable, isTrue);
      expect(timeline[0].startMinute, 420);
      expect(timeline[0].endMinute, 480);

      expect(timeline[1].isAvailable, isFalse);
      expect(timeline[1].startMinute, 480);
      expect(timeline[1].endMinute, 570);
      expect(timeline[1].occupied?.label, 'IT 331');

      expect(timeline[2].isAvailable, isFalse);
      expect(timeline[2].startMinute, 570);
      expect(timeline[2].endMinute, 600);
      expect(timeline[2].occupied?.label, 'Make-up class');

      expect(timeline[3].isAvailable, isTrue);
      expect(timeline[3].startMinute, 600);
      expect(timeline[3].endMinute, 1080);
    });

    test('formatMinuteOfDay and formatMinuteRange format AM, PM, and cross-noon ranges', () {
      expect(formatMinuteOfDay(0), '12:00 AM');
      expect(formatMinuteOfDay(480), '8:00 AM');
      expect(formatMinuteOfDay(720), '12:00 PM');
      expect(formatMinuteOfDay(785), '1:05 PM');

      expect(formatMinuteRange(480, 570), '8:00–9:30 AM');
      expect(formatMinuteRange(780, 960), '1:00–4:00 PM');
      expect(formatMinuteRange(660, 780), '11:00 AM–1:00 PM');
    });
  });

  group('Reservation model', () {
    test('parseDateOnly, formatDateParam, statusLabel, and joined fields', () {
      final parsed = Reservation.parseDateOnly('2026-12-08');
      expect(parsed, DateTime(2026, 12, 8));
      expect(Reservation.formatDateParam(parsed), '2026-12-08');

      final res = Reservation.fromJson({
        'id': 'res-1',
        'room_id': 'room-3',
        'rooms': {'code': 'LAB 3'},
        'requester_id': 'user-1',
        'requester': {'full_name': 'Kurt Villena', 'role': 'student'},
        'decider': {'full_name': 'Lannie Palad'},
        'reservation_date': '2026-12-08',
        'start_minute': 780,
        'end_minute': 900,
        'block': 'CS 3103',
        'participants': 35,
        'purpose': 'Capstone Advising',
        'status': 'approved',
        'decision_note': 'Approved.',
        'decided_by': 'admin-1',
        'decided_at': '2026-12-06T14:00:00Z',
        'created_at': '2026-12-06T12:00:00Z',
      });

      expect(res.roomCode, 'LAB 3');
      expect(res.requesterName, 'Kurt Villena');
      expect(res.requesterRole, 'student');
      expect(res.deciderName, 'Lannie Palad');
      expect(res.reservationDate, DateTime(2026, 12, 8));
      expect(res.statusLabel, 'Approved');
      expect(res.decidedAt, isNotNull);
      expect(res.createdAt, isNotNull);
    });

    test('BusySlot factories map class_schedules and Phase 3 RPC payloads', () {
      const session = ClassSession(
        id: 's1',
        roomId: 'r1',
        subject: 'IT 331',
        instructor: 'John Glenn Manalo',
        block: 'CS 3103',
        dayOfWeek: 0,
        startMinute: 480,
        endMinute: 570,
      );
      final fromClass = BusySlot.fromClassSession(session);
      expect(fromClass.source, 'class_schedule');
      expect(fromClass.label, 'IT 331');
      expect(fromClass.details, 'CS 3103 · John Glenn Manalo');

      final fromBusyRpc = BusySlot.fromBusySlotRpc({
        'reservation_id': 'res-1',
        'room_id': 'r1',
        'reservation_date': '2026-12-08',
        'start_minute': 780,
        'end_minute': 900,
        'purpose': 'Capstone Advising',
        'block': 'CS 3103',
      });
      expect(fromBusyRpc.source, 'reservation');
      expect(fromBusyRpc.label, 'Capstone Advising');
      expect(fromBusyRpc.details, 'CS 3103 · Approved');

      final fromConflictRpc = BusySlot.fromConflictRpc({
        'conflict_source': 'class_schedule',
        'label': 'IT 331 (CS 3103)',
        'start_minute': 480,
        'end_minute': 570,
      });
      expect(fromConflictRpc.source, 'class_schedule');
      expect(fromConflictRpc.label, 'IT 331 (CS 3103)');
      expect(fromConflictRpc.details, 'Recurring class');
    });
  });

  group('Service validation and unconfigured guards', () {
    test('submitReservation and decideReservation validate inputs before network calls', () async {
      await expectLater(
        ReservationService.instance.submitReservation(
          roomId: 'room-1',
          date: DateTime(2026, 12, 8),
          startMinute: 900,
          endMinute: 900,
          participants: 20,
          purpose: 'Study session',
        ),
        throwsArgumentError,
      );

      await expectLater(
        ReservationService.instance.submitReservation(
          roomId: 'room-1',
          date: DateTime(2026, 12, 8),
          startMinute: 780,
          endMinute: 900,
          participants: 0,
          purpose: 'Study session',
        ),
        throwsArgumentError,
      );

      await expectLater(
        ReservationService.instance.submitReservation(
          roomId: 'room-1',
          date: DateTime(2026, 12, 8),
          startMinute: 780,
          endMinute: 900,
          participants: 20,
          purpose: '   ',
        ),
        throwsArgumentError,
      );

      await expectLater(
        ReservationService.instance.decideReservation(
          reservationId: 'res-1',
          status: 'booked',
        ),
        throwsArgumentError,
      );

      await expectLater(
        ReservationService.instance.decideReservation(
          reservationId: 'res-1',
          status: 'pending',
        ),
        throwsArgumentError,
      );
    });

    test('RoomService and ReservationService throw StateError when uninitialized', () async {
      await expectLater(
        RoomService.instance.getRooms(),
        throwsStateError,
      );

      await expectLater(
        ReservationService.instance.checkConflicts(
          roomId: 'room-1',
          date: DateTime(2026, 12, 8),
          startMinute: 480,
          endMinute: 540,
        ),
        throwsStateError,
      );

      expect(
        () => ReservationService.instance.watchMyReservations(),
        throwsStateError,
      );
    });
  });
}
