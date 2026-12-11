import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const _adminPassword = String.fromEnvironment('TEST_ADMIN_PASSWORD');
const _facultyPassword = String.fromEnvironment('TEST_FACULTY_PASSWORD');

const _phase6ReservationId = 'b611951c-85e3-463c-af01-b4d248641029';

bool get _hasLiveEnv =>
    _supabaseUrl.isNotEmpty &&
    _supabaseAnonKey.isNotEmpty &&
    _adminPassword.isNotEmpty &&
    _facultyPassword.isNotEmpty;

SupabaseClient _createClient() {
  return SupabaseClient(
    _supabaseUrl,
    _supabaseAnonKey,
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
}

void main() {
  group(
    'Phase 8 Live E2E Verification',
    skip: _hasLiveEnv
        ? false
        : 'Live E2E requires --dart-define=SUPABASE_URL, SUPABASE_ANON_KEY, '
            'TEST_ADMIN_PASSWORD, TEST_FACULTY_PASSWORD',
    () {
      late SupabaseClient anonClient;
      late SupabaseClient facultyClient;
      late SupabaseClient adminClient;

      setUpAll(() async {
        anonClient = _createClient();
        facultyClient = _createClient();
        adminClient = _createClient();

        await facultyClient.auth.signInWithPassword(
          email: 'faculty@cics.edu.ph',
          password: _facultyPassword,
        );
        await adminClient.auth.signInWithPassword(
          email: 'admin@cics.edu.ph',
          password: _adminPassword,
        );
      });

      tearDownAll(() async {
        await anonClient.dispose();
        await facultyClient.dispose();
        await adminClient.dispose();
      });

      test('1. Anonymous access is blocked across all core tables', () async {
        for (final table in ['rooms', 'class_schedules', 'reservations', 'profiles']) {
          await expectLater(
            anonClient.from(table).select().limit(1),
            throwsA(isA<PostgrestException>()),
          );
        }
      });

      test('2. Faculty role isolation blocks admin actions and role escalation', () async {
        final uid = facultyClient.auth.currentUser!.id;
        final profile = await facultyClient
            .from('profiles')
            .select()
            .eq('id', uid)
            .single();

        expect(profile['role'], 'faculty');

        await expectLater(
          facultyClient.from('profiles').update({'role': 'admin'}).eq('id', uid),
          throwsA(
            isA<PostgrestException>().having(
              (e) => e.message,
              'message',
              contains('Role cannot be changed by user'),
            ),
          ),
        );

        await expectLater(
          facultyClient.from('rooms').insert({
            'code': 'CICS 998',
            'floor': 4,
            'capacity': 30,
            'room_type': 'Lecture Room',
          }),
          throwsA(isA<PostgrestException>()),
        );

        final room = await facultyClient
            .from('rooms')
            .select('id')
            .eq('code', 'CICS 401')
            .single();

        await expectLater(
          facultyClient.from('class_schedules').insert({
            'room_id': room['id'],
            'subject': 'Unauthorized Test',
            'instructor': 'Faculty User',
            'block': 'CS 3103',
            'day_of_week': 5,
            'start_minute': 600,
            'end_minute': 660,
          }),
          throwsA(isA<PostgrestException>()),
        );

        await expectLater(
          facultyClient.rpc(
            'decide_reservation',
            params: {
              'p_reservation_id': _phase6ReservationId,
              'p_status': 'approved',
            },
          ),
          throwsA(
            isA<PostgrestException>().having(
              (e) => e.message,
              'message',
              contains('Administrator privileges required'),
            ),
          ),
        );
      });

      test('3. Conflict RPC and reservation write triggers block invalid inserts', () async {
        final room = await facultyClient
            .from('rooms')
            .select('id')
            .eq('code', 'CICS 401')
            .single();
        final roomId = room['id'] as String;
        final facultyUid = facultyClient.auth.currentUser!.id;

        // 2026-12-14 is a Monday (day_of_week = 0); CICS 401 has seeded class 480..570.
        final conflicts = await facultyClient.rpc(
          'check_room_conflicts',
          params: {
            'p_room_id': roomId,
            'p_date': '2026-12-14',
            'p_start_minute': 480,
            'p_end_minute': 540,
          },
        ) as List<dynamic>;

        expect(conflicts, isNotEmpty);
        expect(
          conflicts.cast<Map<String, dynamic>>().any(
                (row) => row['conflict_source'] == 'class_schedule',
              ),
          isTrue,
        );

        await expectLater(
          facultyClient.from('reservations').insert({
            'room_id': roomId,
            'requester_id': facultyUid,
            'reservation_date': '2026-12-14',
            'start_minute': 480,
            'end_minute': 540,
            'participants': 20,
            'purpose': 'Conflict trigger check',
            'status': 'pending',
          }),
          throwsA(
            isA<PostgrestException>().having(
              (e) => e.message,
              'message',
              contains('Scheduling conflict'),
            ),
          ),
        );

        await expectLater(
          facultyClient.from('reservations').insert({
            'room_id': roomId,
            'requester_id': facultyUid,
            'reservation_date': '2026-12-26',
            'start_minute': 600,
            'end_minute': 660,
            'participants': 999,
            'purpose': 'Capacity trigger check',
            'status': 'pending',
          }),
          throwsA(
            isA<PostgrestException>().having(
              (e) => e.message,
              'message',
              contains('exceed room capacity'),
            ),
          ),
        );
      });

      test('4. Admin room & schedule CRUD works and inactive rooms block booking', () async {
        // Pre-clean leftover CICS 999 if an earlier run aborted.
        await adminClient.from('rooms').delete().eq('code', 'CICS 999');

        final createdRoom = await adminClient
            .from('rooms')
            .insert({
              'code': 'CICS 999',
              'floor': 4,
              'capacity': 25,
              'room_type': 'Lecture Room',
              'equipment': ['Projector', 'Whiteboard'],
              'is_active': true,
            })
            .select()
            .single();

        final roomId = createdRoom['id'] as String;
        expect(createdRoom['code'], 'CICS 999');

        try {
          final createdSchedule = await adminClient
              .from('class_schedules')
              .insert({
                'room_id': roomId,
                'subject': 'IT 399 – E2E Test',
                'instructor': 'Prof. E2E',
                'block': 'CS 3103',
                'day_of_week': 5,
                'start_minute': 600,
                'end_minute': 660,
              })
              .select('*, rooms(code)')
              .single();

          final scheduleId = createdSchedule['id'] as String;

          final conflictsAfterCreate = await facultyClient.rpc(
            'check_room_conflicts',
            params: {
              'p_room_id': roomId,
              'p_date': '2026-12-26',
              'p_start_minute': 600,
              'p_end_minute': 660,
            },
          ) as List<dynamic>;
          expect(conflictsAfterCreate, isNotEmpty);

          final updatedSchedule = await adminClient
              .from('class_schedules')
              .update({'end_minute': 690})
              .eq('id', scheduleId)
              .select()
              .single();
          expect(updatedSchedule['end_minute'], 690);

          await adminClient.from('class_schedules').delete().eq('id', scheduleId);

          final conflictsAfterDelete = await facultyClient.rpc(
            'check_room_conflicts',
            params: {
              'p_room_id': roomId,
              'p_date': '2026-12-26',
              'p_start_minute': 600,
              'p_end_minute': 660,
            },
          ) as List<dynamic>;
          expect(conflictsAfterDelete, isEmpty);

          final updatedRoom = await adminClient
              .from('rooms')
              .update({'is_active': false, 'capacity': 30})
              .eq('id', roomId)
              .select()
              .single();
          expect(updatedRoom['is_active'], isFalse);
          expect(updatedRoom['capacity'], 30);

          await expectLater(
            facultyClient.from('reservations').insert({
              'room_id': roomId,
              'requester_id': facultyClient.auth.currentUser!.id,
              'reservation_date': '2026-12-26',
              'start_minute': 600,
              'end_minute': 660,
              'participants': 20,
              'purpose': 'Inactive room check',
              'status': 'pending',
            }),
            throwsA(
              isA<PostgrestException>().having(
                (e) => e.message,
                'message',
                contains('not available for reservation'),
              ),
            ),
          );
        } finally {
          await adminClient.from('rooms').delete().eq('id', roomId);
        }

        final remaining = await adminClient
            .from('rooms')
            .select('id')
            .eq('id', roomId);
        expect(remaining, isEmpty);
      });

      test('5. Admin approval propagates to AvailCheck and triggers double-booking guard', () async {
        final adminSelect =
            '*, rooms(code), requester:profiles!reservations_requester_id_fkey(full_name, role), '
            'decider:profiles!reservations_decided_by_fkey(full_name)';

        final allReservations =
            await adminClient.from('reservations').select(adminSelect);

        expect(allReservations, isNotEmpty);
        for (final row in allReservations) {
          expect(
            row['status'],
            isIn(const ['pending', 'approved', 'rejected']),
          );
        }

        final target = await adminClient
            .from('reservations')
            .select()
            .eq('id', _phase6ReservationId)
            .single();

        if (target['status'] == 'pending') {
          final dynamic rawDecided = await adminClient.rpc(
            'decide_reservation',
            params: {
              'p_reservation_id': _phase6ReservationId,
              'p_status': 'approved',
              'p_note': 'Approved during Phase 8 live E2E verification',
            },
          );
          final decided = rawDecided is List
              ? rawDecided.first as Map<String, dynamic>
              : rawDecided as Map<String, dynamic>;

          expect(decided['status'], 'approved');
          expect(decided['decided_by'], isNotNull);
        }

        await expectLater(
          adminClient.rpc(
            'decide_reservation',
            params: {
              'p_reservation_id': _phase6ReservationId,
              'p_status': 'rejected',
            },
          ),
          throwsA(
            isA<PostgrestException>().having(
              (e) => e.message,
              'message',
              contains('Only pending reservations can be decided'),
            ),
          ),
        );

        final roomId = target['room_id'] as String;
        final reservationDate = target['reservation_date'] as String;
        final startMinute = target['start_minute'] as int;
        final endMinute = target['end_minute'] as int;

        final busySlots = await facultyClient.rpc(
          'get_room_busy_slots',
          params: {
            'p_room_id': roomId,
            'p_date': reservationDate,
          },
        ) as List<dynamic>;

        expect(
          busySlots.cast<Map<String, dynamic>>().any(
                (slot) =>
                    slot['reservation_id'] == _phase6ReservationId &&
                    slot['start_minute'] == startMinute &&
                    slot['end_minute'] == endMinute,
              ),
          isTrue,
        );

        final overlapEnd =
            startMinute + 60 <= endMinute ? startMinute + 60 : endMinute;
        await expectLater(
          facultyClient.from('reservations').insert({
            'room_id': roomId,
            'requester_id': facultyClient.auth.currentUser!.id,
            'reservation_date': reservationDate,
            'start_minute': startMinute,
            'end_minute': overlapEnd,
            'participants': 15,
            'purpose': 'Double booking guard check',
            'status': 'pending',
          }),
          throwsA(
            isA<PostgrestException>().having(
              (e) => e.message,
              'message',
              contains('Scheduling conflict'),
            ),
          ),
        );
      });

      test('6. Profile pic + phone update and alert read state persist in Supabase', () async {
        final uid = facultyClient.auth.currentUser!.id;
        final original = await facultyClient
            .from('profiles')
            .select()
            .eq('id', uid)
            .single();

        final storagePath = '$uid/e2e_avatar.jpg';
        final dummyBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);

        try {
          await facultyClient.storage.from('avatars').uploadBinary(
                storagePath,
                dummyBytes,
                fileOptions: const FileOptions(
                  upsert: true,
                  contentType: 'image/jpeg',
                ),
              );
          final avatarUrl =
              '${facultyClient.storage.from('avatars').getPublicUrl(storagePath)}?v=1';

          final updated = await facultyClient
              .from('profiles')
              .update({
                'full_name': original['full_name'],
                'contact': '0917-123-4567',
                'avatar_url': avatarUrl,
              })
              .eq('id', uid)
              .select()
              .single();

          expect(updated['contact'], '0917-123-4567');
          expect(updated['avatar_url'], avatarUrl);
        } finally {
          await facultyClient
              .from('profiles')
              .update({
                'full_name': original['full_name'],
                'contact': original['contact'],
                'avatar_url': original['avatar_url'],
              })
              .eq('id', uid);
          await facultyClient.storage.from('avatars').remove([storagePath]);
        }

        final announcements =
            await facultyClient.from('announcements').select('id').limit(1);
        expect(announcements, isNotEmpty);
        final announcementId = announcements.first['id'] as String;

        await facultyClient
            .from('announcement_reads')
            .delete()
            .eq('announcement_id', announcementId)
            .eq('user_id', uid);

        try {
          await facultyClient.from('announcement_reads').insert({
            'announcement_id': announcementId,
            'user_id': uid,
          });

          // Duplicate insert should fail with unique constraint 23505 (handled idempotently by service).
          await expectLater(
            facultyClient.from('announcement_reads').insert({
              'announcement_id': announcementId,
              'user_id': uid,
            }),
            throwsA(
              isA<PostgrestException>().having((e) => e.code, 'code', '23505'),
            ),
          );

          final reads = await facultyClient
              .from('announcement_reads')
              .select('announcement_id')
              .eq('announcement_id', announcementId)
              .eq('user_id', uid);
          expect(reads, hasLength(1));
        } finally {
          await facultyClient
              .from('announcement_reads')
              .delete()
              .eq('announcement_id', announcementId)
              .eq('user_id', uid);
        }
      });
    },
  );
}
