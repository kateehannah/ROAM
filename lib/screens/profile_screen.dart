import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../services/supabase_config.dart';
import 'edit_profile_screen.dart';
import 'dart:typed_data';
import 'change_password_screen.dart';
import 'notification_preferences_screen.dart';
import 'help_support_screen.dart';
import 'signed_out_screen.dart';
import 'schedule_screen.dart';
import 'examination_screen.dart';
<<<<<<< HEAD
=======
import 'faculty_rooms_screen.dart';
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
import 'floor_map_screen.dart';
import 'alerts_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
<<<<<<< HEAD
  String _fullName = '';
  String _schoolId = '';
  String _email = '';
  String _program = '';
  String _block = '';
  String? _avatarUrl;
=======
  String _fullName = 'Yela Cueto';
  String _schoolId = '2023-01245';
  String _email = 'student@example.com';
  String _program = 'BS Computer Science';
  String _block = 'CS 3103';
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
  String _contact = '';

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
        if (profile.schoolId != null && profile.schoolId!.isNotEmpty) {
          _schoolId = profile.schoolId!;
        }
        if (profile.email.isNotEmpty) _email = profile.email;
        if (profile.program != null && profile.program!.isNotEmpty) {
          _program = profile.program!;
        }
        if (profile.block != null && profile.block!.isNotEmpty) {
          _block = profile.block!;
        }
<<<<<<< HEAD
        _block = (profile.block ?? '').trim();
        if (profile.contact != null) _contact = profile.contact!;
        _avatarUrl = profile.avatarUrl;
=======
        if (profile.contact != null) _contact = profile.contact!;
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      });
    } catch (_) {
      // Keep fallback state if profile fetch fails.
    }
  }

  Uint8List? _profileImage;
<<<<<<< HEAD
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
    final words = _fullName.trim().split(RegExp(r'\s+'));

    if (_fullName.trim().isEmpty) return '?';

    if (words.length == 1) {
      return words.first[0].toUpperCase();
    }

    return (words.first[0] + words.last[0]).toUpperCase();
  }

  static const primaryColor = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const headerColor = Color(0xFF4385A0);

  // PROFILE OPTIONS
  Widget _profileOption({
    required String title,
    required VoidCallback onTap,
    bool highlighted = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: highlighted
            ? const Color(0xFFA5D5E1)
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(19),
          side: BorderSide(
            color: highlighted
                ? headerColor
                : const Color(0xFFB9CBD2),
            width: highlighted ? 1.8 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(
              horizontal: 19,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: darkBlue,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward,
                  color: headerColor,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TEMPORARY BUTTON FUNCTION
  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryColor,
      ),
    );
  }
  Future<void> _performSignOut() async {
    try {
      await AuthService.instance.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const SignedOutScreen(),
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
    barrierDismissible: false,
    barrierColor: Colors.black54,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: const Color(0xFFFBDDD9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Could not sign out',
                style: GoogleFonts.poppins(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: darkBlue,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Check your connection and try again. '
                'You are still signed in.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: darkBlue,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 26),

              // TRY AGAIN BUTTON
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _performSignOut();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkBlue,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    'Try again',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // CLOSE BUTTON
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: darkBlue,
                    elevation: 3,
                    side: const BorderSide(
                      color: darkBlue,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    'Close',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
  void _showSignOutDialog() {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black54,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sign out?',
                style: GoogleFonts.poppins(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  color: darkBlue,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'You will need to sign in again to see your '
                'schedule, floor map and alerts. Your '
                'notification preferences stay saved.',
                textAlign: TextAlign.justify,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: darkBlue,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 26),

              // SIGN OUT BUTTON
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
  Navigator.pop(dialogContext);
  _performSignOut();
},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkBlue,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(15),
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

              const SizedBox(height: 16),

              // CLOSE BUTTON
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: darkBlue,
                    elevation: 3,
                    side: const BorderSide(
                      color: darkBlue,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    'Close',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
Widget _buildMenu(BuildContext context) {
  final menuItems = [
    'Home',
    'Class',
<<<<<<< HEAD
=======
    'Rooms',
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    'Floor Map',
    'Examination',
    'Alerts',
    'Profile',
  ];

  return Drawer(
    width: MediaQuery.sizeOf(context).width * 0.63,
    backgroundColor: headerColor,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.zero,
    ),
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CLOSE MENU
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

          // MENU OPTIONS
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 28,
              ),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: item == 'Profile'
                        ? const Color(0xFF8CB8C9)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                     onTap: () {
  Navigator.pop(context);

  if (item == 'Home') {
    Navigator.pop(this.context);
  } else if (item == 'Class') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) => const ScheduleScreen(),
    ),
  );
<<<<<<< HEAD
=======
} else if (item == 'Rooms') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) => const FacultyRoomsScreen(),
    ),
  );
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
} else if (item == 'Floor Map') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) => const FloorMapScreen(),
    ),
  );
} else if (item == 'Examination') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) => const ExaminationScreen(),
    ),
  );
} else if (item == 'Alerts') {
  Navigator.push(
    this.context,
    MaterialPageRoute(
      builder: (context) => const AlertsScreen(),
    ),
  );
} else if (item != 'Profile') {
    _showMessage(
      this.context,
      '$item selected',
    );
  }
},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 13,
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
                );
              },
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
      endDrawer: _buildMenu(context),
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
                width: double.infinity,
                height: 68,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                ),
                decoration: const BoxDecoration(
                  color: headerColor,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  ),
                ),
                child: Row(
                  children: [
                    Image.asset(
  'assets/images/roam_logo_white_header.png',
  width: 125,
  height: 44,
  fit: BoxFit.contain,
),
                    const Spacer(),

                   Builder(
  builder: (drawerContext) {
    return IconButton(
      onPressed: () {
        Scaffold.of(drawerContext).openEndDrawer();
      },
      icon: const Icon(
        Icons.menu_rounded,
        color: Color(0xFFA5D5E1),
        size: 30,
      ),
    );
  },
),
                  ],
                ),
              ),

              // MAIN CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    23, 30, 23, 30,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
<<<<<<< HEAD
                        maxWidth: 700,
=======
                        maxWidth: 420,
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
                      ),
                      child: Column(
                        children: [
                          // PROFILE AVATAR
                          CircleAvatar(
  radius: 55,
  backgroundColor: const Color(0xFF2B6D86),
  backgroundImage: _profileImage != null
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
            fontSize: 36,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        )
      : null,
),

                          const SizedBox(height: 14),

                          // STUDENT NAME
                          Text(
                            _fullName,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              color: darkBlue,
                              height: 1.2,
                            ),
                          ),

                          // STUDENT ROLE AND ID
                          Text(
                            'Student · $_schoolId',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: primaryColor,
                            ),
                          ),

                          const SizedBox(height: 25),

                          // EDIT PROFILE
                          _profileOption(
  title: 'Edit profile',
  highlighted: _selectedOption == 'Edit profile',
  onTap: () async {
    setState(() {
  _selectedOption = 'Edit profile';
});
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
<<<<<<< HEAD
          fullName: _fullName,
          email: _email,
          program: _program,
          block: _block,
          contact: _contact,
          schoolId: _schoolId,
          avatarUrl: _avatarUrl,
          profileImage: _profileImage,
        ),
=======
  fullName: _fullName,
  email: _email,
  program: _program,
  block: _block,
  contact: _contact,
  profileImage: _profileImage,
),
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      ),
    );

    if (result != null && mounted) {
      final newName = (result['fullName'] as String?) ?? _fullName;
<<<<<<< HEAD
      final newContact = (result['contact'] as String?) ?? _contact;
      final pickedImage = result['profileImage'] as Uint8List?;

      try {
        // 1) Upload the new picture (if any) so it is saved, not just shown.
        String? newAvatarUrl;
        if (pickedImage != null) {
          newAvatarUrl = await AuthService.instance.uploadAvatar(pickedImage);
        }

        // 2) Save the editable fields. Program / block / SR-code are admin-assigned.
        await AuthService.instance.updateProfile(
          fullName: newName,
          contact: newContact,
          avatarUrl: newAvatarUrl,
        );

        // 3) Name may have changed -> re-check the enrollment roster.
        final refreshed = await AuthService.instance.syncEnrollment();

        if (!mounted) return;
        setState(() {
          _fullName = refreshed?.fullName ?? newName;
          _contact = refreshed?.contact ?? newContact;
          _program = refreshed?.program ?? _program;
          _block = (refreshed?.block ?? '').trim();
          _avatarUrl = refreshed?.avatarUrl ?? newAvatarUrl ?? _avatarUrl;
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
        _showMessage(this.context, e.message);
        return;
<<<<<<< HEAD
      } on StorageException catch (e) {
        if (!mounted) return;
        _showMessage(this.context, 'Could not upload picture: ${e.message}');
        return;
=======
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      } catch (e) {
        if (!mounted) return;
        _showMessage(this.context, 'Could not update profile: $e');
        return;
      }

      if (!mounted) return;
<<<<<<< HEAD
      _showMessage(
        this.context,
        'Profile updated successfully!',
      );
=======
      setState(() {
        _fullName = newName;
        _email = newEmail;
        _program = newProgram;
        _block = newBlock;
        _contact = newContact;
        _profileImage = newImage;
      });

      _showMessage(
  this.context,
  'Profile updated successfully!',
);
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    }
  },
),

                          // CHANGE PASSWORD
                          _profileOption(
  title: 'Change password',
  highlighted: _selectedOption == 'Change password',
  onTap: () {
    setState(() {
      _selectedOption = 'Change password';
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const ChangePasswordScreen(),
      ),
    );
  },
),

                          // NOTIFICATION PREFERENCES
                         _profileOption(
  title: 'Notification preferences',
  highlighted: _selectedOption == 'Notification preferences',
  onTap: () async {
    setState(() {
      _selectedOption = 'Notification preferences';
    });
    final result = await Navigator.push<List<bool>>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            NotificationPreferencesScreen(
          preferences: _notificationPreferences,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _notificationPreferences = List<bool>.from(result);
      });
    }
  },
),

                          // HELP AND SUPPORT
                         _profileOption(
  title: 'Help and support',
  highlighted: _selectedOption == 'Help and support',
  onTap: () {
    setState(() {
      _selectedOption = 'Help and support';
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const HelpSupportScreen(),
      ),
    );
  },
),

                          const SizedBox(height: 16),

                          // SIGN OUT BUTTON
                          SizedBox(
                            width: 265,
                            height: 45,
                            child: ElevatedButton(
                              onPressed: _showSignOutDialog,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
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
                        ],
                      ),
                    ),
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
