import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/announcement.dart';
import 'supabase_config.dart';

/// Reads the signed-in user's announcements (RLS filters by their block) and
/// stores read state per user so it survives leaving the screen / signing out.
class AnnouncementService {
  AnnouncementService._();

  static final AnnouncementService instance = AnnouncementService._();

  String? _cacheUserId;
  final Set<String> _sessionReadIds = <String>{};

  void clearCache() {
    _cacheUserId = null;
    _sessionReadIds.clear();
  }

  SupabaseClient get _client {
    if (!SupabaseConfig.isInitialized) {
      throw StateError('Supabase is not configured.');
    }
    return Supabase.instance.client;
  }

  Future<List<Announcement>> getMyAnnouncements() async {
    final user = _client.auth.currentUser;
    if (user == null) return const [];

    if (_cacheUserId != user.id) {
      _cacheUserId = user.id;
      _sessionReadIds.clear();
    }

    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      _client
          .from('announcements')
          .select()
          .order('created_at', ascending: false),
      _client
          .from('announcement_reads')
          .select('announcement_id')
          .eq('user_id', user.id),
    ]);

    final rows = (results[0] as List<dynamic>).cast<Map<String, dynamic>>();
    final readIds = (results[1] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map((row) => row['announcement_id'].toString())
        .toSet();

    _sessionReadIds.addAll(readIds);
    readIds.addAll(_sessionReadIds);

    return rows
        .map(
          (row) => Announcement.fromJson(
            row,
            isUnread: !readIds.contains(row['id'].toString()),
          ),
        )
        .toList();
  }

  Future<void> markRead(String announcementId) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    if (_cacheUserId != user.id) {
      _cacheUserId = user.id;
      _sessionReadIds.clear();
    }
    _sessionReadIds.add(announcementId);

    try {
      await _client.from('announcement_reads').insert({
        'announcement_id': announcementId,
        'user_id': user.id,
      });
    } on PostgrestException catch (e) {
      // Unique constraint (already marked read) is idempotent success.
      if (e.code == '23505') return;
      _sessionReadIds.remove(announcementId);
      rethrow;
    } catch (_) {
      _sessionReadIds.remove(announcementId);
      rethrow;
    }
  }

  Future<int> unreadCount() async {
    final items = await getMyAnnouncements();
    return items.where((item) => item.isUnread).length;
  }
}
