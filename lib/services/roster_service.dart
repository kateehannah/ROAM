import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';

/// A row in `public.student_roster` (the admin-managed enrollment list).
class RosterStudent {
  final String id;
  String srCode;
  String fullName;
  String program;
  int yearLevel;
  String block;
  bool isRegistered;

  RosterStudent({
    required this.id,
    required this.srCode,
    required this.fullName,
    required this.program,
    required this.yearLevel,
    required this.block,
    this.isRegistered = false,
  });

  factory RosterStudent.fromJson(Map<String, dynamic> json) {
    return RosterStudent(
      id: (json['id'] ?? '').toString(),
      srCode: (json['sr_code'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      program: (json['program'] ?? '').toString(),
      yearLevel: (json['year_level'] as num?)?.toInt() ?? 1,
      block: (json['block'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toWriteJson() => {
        'sr_code': srCode.trim(),
        'full_name': fullName.trim(),
        'program': program.trim(),
        'year_level': yearLevel,
        'block': block.trim(),
      };
}

/// Admin CRUD for the enrollment roster. Students' profiles follow automatically
/// through database triggers.
class RosterService {
  RosterService._();

  static final RosterService instance = RosterService._();

  SupabaseClient get _client {
    if (!SupabaseConfig.isInitialized) {
      throw StateError('Supabase is not configured.');
    }
    return Supabase.instance.client;
  }

  Future<List<RosterStudent>> getAll() async {
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      _client
          .from('student_roster')
          .select()
          .order('block', ascending: true)
          .order('full_name', ascending: true),
      _client.rpc('registered_sr_codes'),
    ]);

    final rows = (results[0] as List<dynamic>).cast<Map<String, dynamic>>();
    final registered = (results[1] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map((row) => _norm(row['sr_code']?.toString() ?? ''))
        .toSet();

    return rows.map((row) {
      final student = RosterStudent.fromJson(row);
      student.isRegistered = registered.contains(_norm(student.srCode));
      return student;
    }).toList();
  }

  Future<RosterStudent> create(RosterStudent student) async {
    final row = await _client
        .from('student_roster')
        .insert(student.toWriteJson())
        .select()
        .single();
    return RosterStudent.fromJson(row);
  }

  Future<RosterStudent> update(RosterStudent student) async {
    final row = await _client
        .from('student_roster')
        .update(student.toWriteJson())
        .eq('id', student.id)
        .select()
        .single();
    return RosterStudent.fromJson(row);
  }

  Future<void> delete(String id) async {
    await _client.from('student_roster').delete().eq('id', id);
  }

  static String _norm(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
