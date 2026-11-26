import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'edit_profile_screen.dart';
import 'dart:typed_data';
import 'change_password_screen.dart';
import 'notification_preferences_screen.dart';
import 'help_support_screen.dart';
import 'signed_out_screen.dart';
import 'schedule_screen.dart';
import 'examination_screen.dart';
import 'floor_map_screen.dart';
import 'alerts_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() =>
      _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _fullName = 'Yela Cueto';
  String _email = 'student@example.com';
  String _program = 'BS Computer Science';
  String _block = 'CS 3103';
  String _contact = '';

  Uint8List? _profileImage;
  String _selectedOption = 'Edit profile';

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
  // Reserved for backend sign-out error handling.
// ignore: unused_element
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

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const SignedOutScreen(),
                      ),
                      (route) => false,
                    );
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

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (context) =>
          const SignedOutScreen(),
    ),
    (route) => false,
  );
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
                        maxWidth: 420,
                      ),
                      child: Column(
                        children: [
                          // PROFILE AVATAR
                          CircleAvatar(
  radius: 55,
  backgroundColor: const Color(0xFF2B6D86),
  backgroundImage: _profileImage != null
      ? MemoryImage(_profileImage!)
      : null,
  child: _profileImage == null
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
                            'Student · 2023-01245',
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
  fullName: _fullName,
  email: _email,
  program: _program,
  block: _block,
  contact: _contact,
  profileImage: _profileImage,
),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _fullName = result['fullName'] ?? _fullName;
        _email = result['email'] ?? _email;
        _program = result['program'] ?? _program;
        _block = result['block'] ?? _block;
        _contact = result['contact'] ?? _contact;
        _profileImage = result['profileImage'] as Uint8List?;
      });

      _showMessage(
  this.context,
  'Profile updated successfully!',
);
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
