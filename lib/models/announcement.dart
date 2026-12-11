/// A row in `public.announcements`, plus whether the current user has read it.
class Announcement {
  final String id;
  final String title;
  final String subject;
  final String subtitle;
  final String details;
  final String? targetBlock;
  final DateTime createdAt;
  bool isUnread;

  Announcement({
    required this.id,
    required this.title,
    required this.subject,
    required this.subtitle,
    required this.details,
    required this.createdAt,
    this.targetBlock,
    this.isUnread = true,
  });

  factory Announcement.fromJson(
    Map<String, dynamic> json, {
    required bool isUnread,
  }) {
    return Announcement(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      subtitle: (json['subtitle'] ?? '').toString(),
      details: (json['details'] ?? '').toString(),
      targetBlock: json['target_block'] as String?,
      createdAt:
          DateTime.tryParse((json['created_at'] ?? '').toString()) ??
              DateTime.now(),
      isUnread: isUnread,
    );
  }
}
