/// Represents a row in `public.reservations` with optional joined details.
class Reservation {
  final String id;
  final String roomId;
  final String? roomCode;
  final String requesterId;
  final String? requesterName;
  final String? requesterRole;
  final DateTime reservationDate;
  final int startMinute;
  final int endMinute;
  final String? block;
  final int participants;
  final String purpose;
  final String status;
  final String? decisionNote;
  final String? decidedBy;
  final String? deciderName;
  final DateTime? decidedAt;
  final DateTime? createdAt;

  const Reservation({
    required this.id,
    required this.roomId,
    this.roomCode,
    required this.requesterId,
    this.requesterName,
    this.requesterRole,
    required this.reservationDate,
    required this.startMinute,
    required this.endMinute,
    this.block,
    required this.participants,
    required this.purpose,
    required this.status,
    this.decisionNote,
    this.decidedBy,
    this.deciderName,
    this.decidedAt,
    this.createdAt,
  });

  /// Parses a Postgres `YYYY-MM-DD` date string into a local date without UTC drift.
  static DateTime parseDateOnly(String value) {
    final datePart = value.split('T').first.trim();
    final segments = datePart.split('-');
    if (segments.length == 3) {
      final year = int.tryParse(segments[0]);
      final month = int.tryParse(segments[1]);
      final day = int.tryParse(segments[2]);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }
    return DateTime.parse(value);
  }

  /// Formats a [DateTime] as `YYYY-MM-DD` for Postgres `date` columns and RPC params.
  static String formatDateParam(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  factory Reservation.fromJson(Map<String, dynamic> json) {
    final roomJoin = json['rooms'];
    final requesterJoin = json['requester'];
    final deciderJoin = json['decider'];

    final roomCode =
        roomJoin is Map<String, dynamic> ? roomJoin['code']?.toString() : null;
    final requesterName = requesterJoin is Map<String, dynamic>
        ? requesterJoin['full_name']?.toString()
        : null;
    final requesterRole = requesterJoin is Map<String, dynamic>
        ? requesterJoin['role']?.toString()
        : null;
    final deciderName = deciderJoin is Map<String, dynamic>
        ? deciderJoin['full_name']?.toString()
        : null;

    final rawDate = (json['reservation_date'] ?? '').toString();
    final rawDecidedAt = json['decided_at']?.toString();
    final rawCreatedAt = json['created_at']?.toString();

    return Reservation(
      id: (json['id'] ?? '').toString(),
      roomId: (json['room_id'] ?? '').toString(),
      roomCode: roomCode,
      requesterId: (json['requester_id'] ?? '').toString(),
      requesterName: requesterName,
      requesterRole: requesterRole,
      reservationDate: rawDate.isNotEmpty
          ? parseDateOnly(rawDate)
          : DateTime.now(),
      startMinute: (json['start_minute'] as num?)?.toInt() ?? 0,
      endMinute: (json['end_minute'] as num?)?.toInt() ?? 0,
      block: json['block'] as String?,
      participants: (json['participants'] as num?)?.toInt() ?? 0,
      purpose: (json['purpose'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      decisionNote: json['decision_note'] as String?,
      decidedBy: json['decided_by'] as String?,
      deciderName: deciderName,
      decidedAt: rawDecidedAt != null ? DateTime.tryParse(rawDecidedAt) : null,
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Pending';
    }
  }
}
