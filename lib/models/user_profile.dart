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

