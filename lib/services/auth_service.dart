<<<<<<< HEAD
import 'dart:typed_data';

=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import 'supabase_config.dart';

/// Thrown when an authenticated account belongs to a different role portal.
class RoleMismatchException implements Exception {
  final String actualRole;

  const RoleMismatchException(this.actualRole);

  @override
  String toString() => 'Account is registered as $actualRole.';
}

/// Centralized Supabase authentication and profile management service.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  UserProfile? cachedProfile;

  SupabaseClient get _client {
    if (!SupabaseConfig.isInitialized) {
      throw const AuthException(
        'Supabase is not configured. Run with '
        '--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...',
      );
    }
    return Supabase.instance.client;
  }

  User? get currentUser =>
      SupabaseConfig.isInitialized ? Supabase.instance.client.auth.currentUser : null;

  Future<UserProfile?> getCurrentProfile({bool forceRefresh = false}) async {
    final user = currentUser;
    if (user == null) {
      cachedProfile = null;
      return null;
    }

    if (!forceRefresh && cachedProfile?.id == user.id) {
      return cachedProfile;
    }

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) return null;

    cachedProfile = UserProfile.fromJson(data);
    return cachedProfile;
  }

  /// Returns true when Supabase returns an active session (e.g. Confirm email is OFF).
  Future<bool> signUp({
    required String fullName,
    required String schoolId,
    required String email,
    required String program,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim().toLowerCase(),
      password: password,
      data: {
        'full_name': fullName.trim(),
        'school_id': schoolId.trim(),
        'program': program.trim(),
      },
    );
    cachedProfile = null;
    final identities = response.user?.identities;
    if (response.session == null && identities != null && identities.isEmpty) {
      throw const AuthException(
        'An account with this email already exists. Please sign in instead.',
      );
    }
    return response.session != null;
  }

  Future<UserProfile> signInWithRole({
    required String email,
    required String password,
    required String expectedRole,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final response = await _client.auth.signInWithPassword(
      email: normalizedEmail,
      password: password,
    );

    if (response.user == null) {
      throw const AuthException('Unable to sign in. Please try again.');
    }

    final profile = await getCurrentProfile(forceRefresh: true);
    if (profile == null) {
      await _client.auth.signOut();
      cachedProfile = null;
      throw const AuthException(
        'Account profile not found. Please contact an administrator.',
      );
    }

    if (profile.role.toLowerCase() != expectedRole.toLowerCase()) {
      await _client.auth.signOut();
      cachedProfile = null;
      throw RoleMismatchException(profile.roleLabel);
    }

    return profile;
  }

  Future<void> verifyEmailOtp({
    required String email,
    required String token,
    OtpType type = OtpType.signup,
  }) async {
    await _client.auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: token.trim(),
      type: type,
    );
  }

  Future<void> resendSignupOtp(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email.trim().toLowerCase(),
    );
  }

  Future<void> sendPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim().toLowerCase());
  }

  Future<void> completePasswordReset({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    await _client.auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: token.trim(),
      type: OtpType.recovery,
    );
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final email = currentUser?.email;
    if (email == null || email.isEmpty) {
      throw const AuthException('No signed-in user.');
    }

    // Re-authenticate with the current password before changing credentials.
    await _client.auth.signInWithPassword(
      email: email,
      password: currentPassword,
    );
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

<<<<<<< HEAD
  /// Updates only the fields a user may edit themselves. Program, block, year level
  /// and SR-code come from the admin-managed enrollment roster.
  Future<UserProfile> updateProfile({
    required String fullName,
    String? contact,
    String? office,
    String? avatarUrl,
=======
  Future<UserProfile> updateProfile({
    required String fullName,
    String? program,
    String? block,
    String? contact,
    String? office,
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  }) async {
    final user = currentUser;
    if (user == null) {
      throw const AuthException('No signed-in user.');
    }

    final existing = cachedProfile ?? await getCurrentProfile(forceRefresh: true);
    final draft = UserProfile(
      id: user.id,
      fullName: fullName,
      schoolId: existing?.schoolId,
      email: existing?.email ?? user.email ?? '',
      role: existing?.role ?? 'student',
<<<<<<< HEAD
      contact: contact ?? existing?.contact,
      office: office ?? existing?.office,
      avatarUrl: avatarUrl ?? existing?.avatarUrl,
=======
      program: program ?? existing?.program,
      block: block ?? existing?.block,
      contact: contact ?? existing?.contact,
      office: office ?? existing?.office,
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    );

    final updated = await _client
        .from('profiles')
        .update(draft.toUpdateJson())
        .eq('id', user.id)
        .select()
        .single();

    cachedProfile = UserProfile.fromJson(updated);
    return cachedProfile!;
  }

<<<<<<< HEAD
  /// Uploads [bytes] as the signed-in user's profile picture and returns its URL.
  Future<String> uploadAvatar(Uint8List bytes) async {
    final user = currentUser;
    if (user == null) {
      throw const AuthException('No signed-in user.');
    }

    final path = '${user.id}/avatar.jpg';
    final storage = _client.storage.from('avatars');
    await storage.uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(
        upsert: true,
        contentType: 'image/jpeg',
      ),
    );

    // Cache-bust so the new picture shows immediately after replacing the old one.
    return '${storage.getPublicUrl(path)}?v=${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Re-checks the enrollment roster for the signed-in student (SR-code + full name).
  /// Returns the refreshed profile.
  Future<UserProfile?> syncEnrollment() async {
    if (currentUser == null) return null;
    try {
      await _client.rpc('sync_my_enrollment');
    } catch (_) {
      // Fall through and just reload the profile.
    }
    return getCurrentProfile(forceRefresh: true);
  }

=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  Future<void> signOut() async {
    if (SupabaseConfig.isInitialized) {
      await _client.auth.signOut();
    }
    cachedProfile = null;
  }
}

