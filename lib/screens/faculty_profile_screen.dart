
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../services/supabase_config.dart';
import 'faculty_help_support_screen.dart';

import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import 'notification_preferences_screen.dart';
import 'faculty_schedule_screen.dart';
import 'faculty_examination_screen.dart';
import 'faculty_rooms_screen.dart';
import 'floor_map_screen.dart';
import 'signed_out_screen.dart';

class FacultyProfileScreen extends StatefulWidget {
  const FacultyProfileScreen({super.key});

  @override
  State<FacultyProfileScreen> createState() =>
      _FacultyProfileScreenState();
}

class _FacultyProfileScreenState
    extends State<FacultyProfileScreen> {
  static const primary = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const header = Color(0xFF4385A0);

  String _fullName = 'John Glenn Manalo';
  String _email = 'faculty@example.com';
<<<<<<< HEAD
=======
  String _program = 'BS Computer Science';
  String _block = 'CS 3103';
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  String _contact = '0917 123 4567';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (!SupabaseConfig.isInitialized ||
        AuthService.instance.currentUser == null) {
      return;
    }

    try {
      final profile = await AuthService.instance.getCurrentProfile();
      if (!mounted || profile == null) return;
      setState(() {
        if (profile.fullName.isNotEmpty) _fullName = profile.fullName;
        if (profile.email.isNotEmpty) _email = profile.email;
<<<<<<< HEAD
        if (profile.contact != null) _contact = profile.contact!;
        _avatarUrl = profile.avatarUrl;
=======
        if (profile.program != null && profile.program!.isNotEmpty) {
          _program = profile.program!;
        }
        if (profile.block != null && profile.block!.isNotEmpty) {
          _block = profile.block!;
        }
        if (profile.contact != null) _contact = profile.contact!;
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      });
    } catch (_) {
      // Keep fallback state if profile fetch fails.
    }
  }

  Uint8List? _profileImage;
<<<<<<< HEAD
  String? _avatarUrl;

  String _selectedOption = '';
=======

  String _selectedOption = 'Edit profile';
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

  List<bool> _notificationPreferences = [
    true,
    true,
    true,
    true,
    false,
  ];

  String get _initials {
    final names = _fullName
        .trim()
        .split(RegExp(r'\s+'));

    if (names.length >= 2) {
      return (
        names.first[0] + names.last[0]
      ).toUpperCase();
    }

    return names.first.isNotEmpty
        ? names.first[0].toUpperCase()
        : 'F';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primary,
      ),
    );
  }

  // EDIT PROFILE
  Future<void> _openEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          fullName: _fullName,
          email: _email,
<<<<<<< HEAD
          contact: _contact,
          avatarUrl: _avatarUrl,
          profileImage: _profileImage,
          showAcademicInfo: false,
=======
          program: _program,
          block: _block,
          contact: _contact,
          profileImage: _profileImage,
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
        ),
      ),
    );

    if (!mounted || result == null) return;

    if (result is Map) {
      final newName = (result['fullName'] as String?) ?? _fullName;
<<<<<<< HEAD
      final newContact = (result['contact'] as String?) ?? _contact;
      final pickedImage = result['profileImage'] as Uint8List?;

      try {
        // Upload the picture first so it is saved and survives leaving the page.
        String? newAvatarUrl;
        if (pickedImage != null) {
          newAvatarUrl = await AuthService.instance.uploadAvatar(pickedImage);
        }

        final updated = await AuthService.instance.updateProfile(
          fullName: newName,
          contact: newContact,
          avatarUrl: newAvatarUrl,
        );

        if (!mounted) return;
        setState(() {
          _fullName = updated.fullName;
          _contact = updated.contact ?? newContact;
          _avatarUrl = updated.avatarUrl ?? _avatarUrl;
          _profileImage = null;
        });
=======
      final newEmail = (result['email'] as String?) ?? _email;
      final newProgram = (result['program'] as String?) ?? _program;
      final newBlock = (result['block'] as String?) ?? _block;
      final newContact = (result['contact'] as String?) ?? _contact;
      final newImage = result['profileImage'] as Uint8List?;

      try {
        await AuthService.instance.updateProfile(
          fullName: newName,
          program: newProgram,
          block: newBlock,
          contact: newContact,
        );
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      } on AuthException catch (e) {
        if (!mounted) return;
        _showMessage(e.message);
        return;
<<<<<<< HEAD
      } on StorageException catch (e) {
        if (!mounted) return;
        _showMessage('Could not upload picture: ${e.message}');
        return;
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      } catch (e) {
        if (!mounted) return;
        _showMessage('Could not update profile: $e');
        return;
      }

      if (!mounted) return;
<<<<<<< HEAD
=======
      setState(() {
        _fullName = newName;
        _email = newEmail;
        _program = newProgram;
        _block = newBlock;
        _contact = newContact;
        _profileImage = newImage;
      });

>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      _showMessage(
        'Profile updated successfully!',
      );
    }
  }

  // CHANGE PASSWORD
  void _openChangePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const ChangePasswordScreen(),
      ),
    );
  }

  // NOTIFICATION PREFERENCES
  Future<void> _openNotificationPreferences() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            NotificationPreferencesScreen(
          preferences: List<bool>.from(
            _notificationPreferences,
          ),
        ),
      ),
    );

    if (!mounted) return;

    if (result is List<bool>) {
      setState(() {
        _notificationPreferences =
            List<bool>.from(result);
      });
    }
  }

  // TEMPORARY HELP AND SUPPORT CONNECTION
  void _openHelpSupport() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          const FacultyHelpSupportScreen(),
    ),
  );
}

  // PROFILE OPTION CARD
  Widget _profileOption({
    required String title,
    required VoidCallback onTap,
  }) {
    final highlighted = _selectedOption == title;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Material(
        color: highlighted
            ? const Color(0xFFA5D5E1)
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: BorderSide(
            color: highlighted
                ? header
                : const Color(0xFFB4CED9),
            width: 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedOption = title;
            });

            onTap();
          },
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: darkBlue,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward,
                  color: header,
                  size: 23,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // REUSABLE DIALOG BUTTON
  Widget _dialogButton({
    required String title,
    required VoidCallback onPressed,
    bool outlined = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              outlined ? Colors.white : darkBlue,
          foregroundColor:
              outlined ? darkBlue : Colors.white,
          elevation: 3,
          side: BorderSide(
            color: outlined ? header : darkBlue,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // SIGN OUT CONFIRMATION
  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Sign out?',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'You will need to sign in again to '
                  'view your schedules and book rooms.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 26),

                _dialogButton(
                  title: 'Sign out',
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _performSignOut();
                  },
                ),

                const SizedBox(height: 12),

                _dialogButton(
                  title: 'Close',
                  outlined: true,
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _performSignOut() async {
    try {
      await AuthService.instance.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const SignedOutScreen(role: 'Faculty'),
        ),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;
      _showSignOutErrorDialog();
    }
  }

  void _showSignOutErrorDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: const Color(0xFFFBDDD9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Could not sign out',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Check your connection and try again. '
                  'You are still signed in.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 24),

                _dialogButton(
                  title: 'Try again',
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _showSignOutDialog();
                  },
                ),

                const SizedBox(height: 12),

                _dialogButton(
                  title: 'Close',
                  outlined: true,
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // FACULTY HAMBURGER MENU
  Widget _buildMenu() {
    final items = [
      'Home',
      'Class',
      'Floor Map',
      'Examination',
      'Rooms',
      'Profile',
    ];

    return Drawer(
      width: MediaQuery.sizeOf(context).width * 0.63,
      backgroundColor: header,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 68,
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.menu_rounded,
                  color: Color(0xFFA5D5E1),
                  size: 30,
                ),
              ),
            ),

            const SizedBox(height: 22),

            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 4,
                ),
                child: Material(
                  color: item == 'Profile'
                      ? const Color(0xFF8EB9CB)
                      : Colors.transparent,
                  borderRadius:
                      BorderRadius.circular(30),
                  child: InkWell(
                    borderRadius:
                        BorderRadius.circular(30),
                    onTap: () {
                      Navigator.pop(context);

                      Widget? destination;

                      switch (item) {
                        case 'Home':
                          Navigator.pop(this.context);
                          return;

                        case 'Class':
                          destination =
                              const FacultyScheduleScreen();
                          break;

                        case 'Floor Map':
                          destination =
                              const FloorMapScreen();
                          break;

                        case 'Examination':
                          destination =
                              const FacultyExaminationScreen();
                          break;

                        case 'Rooms':
                          destination =
                              const FacultyRoomsScreen();
                          break;

                        default:
                          return;
                      }

                      final screen = destination;

                      Navigator.push(
                        this.context,
                        MaterialPageRoute(
                          builder: (context) => screen,
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Text(
                        item,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: _buildMenu(),
      drawerScrimColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8F5FA),
              Color(0xFFA5D5E1),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // HEADER
              Container(
                height: 68,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                ),
                decoration: const BoxDecoration(
                  color: header,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(26),
                    bottomRight: Radius.circular(26),
                  ),
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(
                      'assets/images/roam_logo_white_header.png',
                      width: 125,
                      height: 44,
                      fit: BoxFit.contain,
                    ),

                    Builder(
                      builder: (drawerContext) {
                        return IconButton(
                          onPressed: () {
                            Scaffold.of(drawerContext)
                                .openEndDrawer();
                          },
                          icon: const Icon(
                            Icons.menu,
                            color: Color(0xFFA5D5E1),
                            size: 30,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // PROFILE CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 76,
                        backgroundColor: primary,
                        backgroundImage:
                            _profileImage != null
                            ? MemoryImage(_profileImage!)
<<<<<<< HEAD
                            : (_avatarUrl != null && _avatarUrl!.isNotEmpty
                                ? NetworkImage(_avatarUrl!) as ImageProvider
                                : null),
                        child: (_profileImage == null &&
                                (_avatarUrl == null || _avatarUrl!.isEmpty))
=======
                            : null,
                        child: _profileImage == null
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
                            ? Text(
                                _initials,
                                style: GoogleFonts.poppins(
                                  fontSize: 48,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),

                      const SizedBox(height: 15),

                      Text(
                        _fullName,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: darkBlue,
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        'Faculty',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: primary,
                        ),
                      ),

                      const SizedBox(height: 25),

                      _profileOption(
                        title: 'Edit profile',
                        onTap: _openEditProfile,
                      ),

                      _profileOption(
                        title: 'Change password',
                        onTap: _openChangePassword,
                      ),

                      _profileOption(
                        title: 'Notification preferences',
                        onTap:
                            _openNotificationPreferences,
                      ),

                      _profileOption(
                        title: 'Help and support',
                        onTap: _openHelpSupport,
                      ),

                      const SizedBox(height: 14),

                      SizedBox(
                        width: 265,
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _showSignOutDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            'Sign out',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
