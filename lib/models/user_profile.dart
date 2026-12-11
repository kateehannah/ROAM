/// Represents a row in `public.profiles`.
class UserProfile {
  final String id;
  final String fullName;
  final String? schoolId;
  final String email;
  final String role;
  final String? program;
  final String? block;
  final String? contact;
  final String? office;
<<<<<<< HEAD
  final int? yearLevel;
  final String? avatarUrl;
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

  const UserProfile({
    required this.id,
    required this.fullName,
    this.schoolId,
    required this.email,
    required this.role,
    this.program,
    this.block,
    this.contact,
    this.office,
<<<<<<< HEAD
    this.yearLevel,
    this.avatarUrl,
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      schoolId: json['school_id'] as String?,
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'student').toString(),
      program: json['program'] as String?,
      block: json['block'] as String?,
      contact: json['contact'] as String?,
      office: json['office'] as String?,
<<<<<<< HEAD
      yearLevel: (json['year_level'] as num?)?.toInt(),
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  /// Self-editable profile fields only. `role`, `program`, `block`, `year_level`
  /// and `school_id` are assigned by the admin (enrollment roster) and are never
  /// sent from the client.
  Map<String, dynamic> toUpdateJson() {
    return {
      'full_name': fullName.trim(),
      'contact': _nullIfEmpty(contact),
      'office': _nullIfEmpty(office),
      'avatar_url': _nullIfEmpty(avatarUrl),
    };
  }

  /// True once the admin has assigned this student to a block.
  bool get hasBlock => (block ?? '').trim().isNotEmpty;

=======
    );
  }

  /// Editable profile fields only; `id` and `role` are excluded for security.
  Map<String, dynamic> toUpdateJson() {
    return {
      'full_name': fullName.trim(),
      'program': _nullIfEmpty(program),
      'block': _nullIfEmpty(block),
      'contact': _nullIfEmpty(contact),
      'office': _nullIfEmpty(office),
    };
  }

>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  static String? _nullIfEmpty(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String get roleLabel {
    switch (role) {
      case 'admin':
        return 'Admin';
      case 'faculty':
        return 'Faculty';
      default:
        return 'Student';
    }
  }

  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first[0].toUpperCase();
    return (words.first[0] + words.last[0]).toUpperCase();
  }
}

