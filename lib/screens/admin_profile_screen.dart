
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/supabase_config.dart';
import 'admin_approvals_screen.dart';
import 'admin_sign_in_screen.dart';

// ADMIN ACCOUNT SESSION CACHE
class AdminAccount {
  static String name = 'Lannie Palad';
  static String email = 'lannie.palad@cics.edu.ph';
  static String office = 'CICS Building';

  static String passwordChanged = 'Recently';
  static String lastSignIn = 'Active session';

  static void syncFromProfile(UserProfile profile) {
    if (profile.fullName.trim().isNotEmpty) {
      name = profile.fullName.trim();
    }
    if (profile.email.trim().isNotEmpty) {
      email = profile.email.trim();
    }
    if (profile.office != null && profile.office!.trim().isNotEmpty) {
      office = profile.office!.trim();
    }
  }

  static String get initials {
    final names = name.trim().split(RegExp(r'\s+'));

    return names
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }
}

// SIGN OUT CONFIRMATION
Future<void> showAdminSignOutDialog(
  BuildContext context,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(
            color: AdminDesktopUI.primary,
            width: 2,
          ),
        ),
        child: SizedBox(
          width: 440,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Sign out of ROAM?',
                  style: AdminDesktopUI.style(
                    24,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'You can sign in again with '
                  'your institutional account.',
                  style: AdminDesktopUI.style(
                    14,
                    color: AdminDesktopUI.muted,
                  ),
                ),
                const SizedBox(height: 36),
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.end,
                  children: [
                    AdminDesktopUI.button(
                      'Cancel',
                      () => Navigator.pop(
                        dialogContext,
                        false,
                      ),
                      filled: false,
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(
                          dialogContext,
                          true,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFC77474),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize:
                            const Size(112, 40),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Sign Out',
                        style: AdminDesktopUI.style(
                          14,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  if (confirmed == true && context.mounted) {
    try {
      await AuthService.instance.signOut();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not sign out: $e'),
            backgroundColor: AdminDesktopUI.red,
          ),
        );
      }
      return;
    }

    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const AdminSignInScreen(),
      ),
      (route) => false,
    );
  }
}

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() =>
      _AdminProfileScreenState();
}

class _AdminProfileScreenState
    extends State<AdminProfileScreen> {
  static const primary = AdminDesktopUI.primary;
  static const muted = AdminDesktopUI.muted;
  static const red = AdminDesktopUI.red;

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
        AdminAccount.syncFromProfile(profile);
      });
    } catch (_) {
      // Keep current cached admin display values if profile refresh fails.
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primary,
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    bool password = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AdminDesktopUI.style(14),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            obscureText: password,
            enableSuggestions: !password,
            autocorrect: !password,
            style: AdminDesktopUI.style(14),
            decoration:
                AdminDesktopUI.inputDecoration()
                    .copyWith(
              hintText: hint,
              hintStyle: AdminDesktopUI.style(
                14,
                color: muted,
              ),
              errorBorder: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: red,
                ),
              ),
              focusedErrorBorder:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: red,
                ),
              ),
            ),
            validator: validator,
          ),
        ],
      ),
    );
  }

  Widget _dialog({
    required String title,
    required Widget child,
  }) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: primary,
          width: 2,
        ),
      ),
      child: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AdminDesktopUI.style(
                  24,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              child,
            ],
          ),
        ),
      ),
    );
  }

  // EDIT PROFILE OVERLAY
  Future<void> _editProfile() async {
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(
      text: AdminAccount.name,
    );

    final officeController = TextEditingController(
      text: AdminAccount.office,
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return _dialog(
          title: 'Edit Profile',
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(
                  'Name',
                  nameController,
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Name is required.';
                    }
                    return null;
                  },
                ),
                _field(
                  'Office',
                  officeController,
                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Office is required.';
                    }
                    return null;
                  },
                ),
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.end,
                  children: [
                    AdminDesktopUI.button(
                      'Cancel',
                      () => Navigator.pop(
                        dialogContext,
                        false,
                      ),
                      filled: false,
                    ),
                    const SizedBox(width: 12),
                    AdminDesktopUI.button(
                      'Save Profile',
                      () async {
                        if (!formKey.currentState!
                            .validate()) {
                          return;
                        }

                        final newName =
                            nameController.text.trim();
                        final newOffice =
                            officeController.text.trim();

                        try {
                          final updated = await AuthService.instance
                              .updateProfile(
                            fullName: newName,
                            office: newOffice,
                          );
                          AdminAccount.syncFromProfile(updated);
                        } on AuthException catch (e) {
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text(e.message),
                                backgroundColor: red,
                              ),
                            );
                          }
                          return;
                        } catch (e) {
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text('Could not save profile: $e'),
                                backgroundColor: red,
                              ),
                            );
                          }
                          return;
                        }

                        if (!dialogContext.mounted) return;
                        Navigator.pop(
                          dialogContext,
                          true,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 500), () {
  nameController.dispose();
  officeController.dispose();
});

    if (mounted && saved == true) {
      setState(() {});
      _message('Profile updated.');
    }
  }

  // CHANGE PASSWORD OVERLAY
  Future<void> _changePassword() async {
    final formKey = GlobalKey<FormState>();

    final currentController =
        TextEditingController();

    final newController =
        TextEditingController();

    final confirmController =
        TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return _dialog(
          title: 'Change Password',
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(
                  'Current password',
                  currentController,
                  hint: 'Enter current password',
                  password: true,
                  validator: (value) {
                    if (value == null ||
                        value.isEmpty) {
                      return 'Enter current password.';
                    }

                    return null;
                  },
                ),
                _field(
                  'New password',
                  newController,
                  hint: 'Enter new password',
                  password: true,
                  validator: (value) {
                    if (value == null ||
                        value.length < 8) {
                      return 'Use at least 8 characters.';
                    }

                    if (value ==
                        currentController.text) {
                      return 'Choose a different password.';
                    }

                    return null;
                  },
                ),
                _field(
                  'Confirm password',
                  confirmController,
                  hint: 'Re-enter new password',
                  password: true,
                  validator: (value) {
                    if (value != newController.text) {
                      return 'Passwords do not match.';
                    }

                    return null;
                  },
                ),
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.end,
                  children: [
                    AdminDesktopUI.button(
                      'Cancel',
                      () => Navigator.pop(
                        dialogContext,
                        false,
                      ),
                      filled: false,
                    ),
                    const SizedBox(width: 12),
                    AdminDesktopUI.button(
                      'Save Password',
                      () async {
                        if (!formKey.currentState!
                            .validate()) {
                          return;
                        }

                        try {
                          await AuthService.instance.updatePassword(
                            currentPassword: currentController.text,
                            newPassword: newController.text,
                          );
                        } on AuthException catch (e) {
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text(e.message),
                                backgroundColor: red,
                              ),
                            );
                          }
                          return;
                        } catch (e) {
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text('Could not update password: $e'),
                                backgroundColor: red,
                              ),
                            );
                          }
                          return;
                        }

                        final now = DateTime.now();

                        const months = [
                          'Jan', 'Feb', 'Mar',
                          'Apr', 'May', 'Jun',
                          'Jul', 'Aug', 'Sep',
                          'Oct', 'Nov', 'Dec',
                        ];

                        AdminAccount.passwordChanged =
                            'Changed '
                            '${months[now.month - 1]} '
                            '${now.day}';

                        if (!dialogContext.mounted) return;
                        Navigator.pop(
                          dialogContext,
                          true,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 500), () {
  currentController.dispose();
  newController.dispose();
  confirmController.dispose();
});

    if (mounted && saved == true) {
      setState(() {});
      _message('Password updated.');
    }
  }

  Widget _divider() {
    return const Divider(
      height: 1,
      color: Color(0xFFDDEAF0),
    );
  }

  // PERSONAL INFORMATION PANEL
  Widget _personalInformation() {
    return AdminDesktopUI.panel(
      ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: 500,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: primary,
                  child: Text(
                    AdminAccount.initials,
                    style: AdminDesktopUI.style(
                      26,
                      color: Colors.white,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        AdminAccount.name,
                        style: AdminDesktopUI.style(
                          28,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Administrator · '
                        '${AdminAccount.office}',
                        style: AdminDesktopUI.style(
                          14,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            AdminDesktopUI.title(
              'Personal Information',
            ),
            const SizedBox(height: 20),
            AdminDesktopUI.detailRow(
              'Name',
              AdminAccount.name,
            ),
            _divider(),
            AdminDesktopUI.detailRow(
              'Role',
              'Administrator',
            ),
            _divider(),
            AdminDesktopUI.detailRow(
              'Email',
              AdminAccount.email,
            ),
            _divider(),
            AdminDesktopUI.detailRow(
              'Office',
              AdminAccount.office,
            ),
            _divider(),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                AdminDesktopUI.button(
                  'Edit Profile',
                  _editProfile,
                  filled: false,
                ),
                AdminDesktopUI.button(
                  'Change Password',
                  _changePassword,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // SECURITY PANEL
  Widget _securityPanel() {
    return AdminDesktopUI.panel(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          AdminDesktopUI.title('Security'),
          const SizedBox(height: 20),
          AdminDesktopUI.detailRow(
            'Password last changed',
            AdminAccount.passwordChanged,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Two-step verification',
                  style: AdminDesktopUI.style(
                    14,
                    color: muted,
                  ),
                ),
              ),
              Tooltip(
                message: 'Sample status — demo only',
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDFF3EA),
                    borderRadius:
                        BorderRadius.circular(7),
                  ),
                  child: Text(
                    'On',
                    style: AdminDesktopUI.style(
                      12,
                      color: const Color(0xFF1B684D),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AdminDesktopUI.detailRow(
            'Last sign-in',
            AdminAccount.lastSignIn,
          ),
        ],
      ),
    );
  }

  // RECENT ACTIVITY PANEL
  Widget _recentActivity() {
    const activities = [
      ['Approved LAB 4 booking', 'Nov 30'],
      ['Updated report RR-0142', 'Nov 24'],
      ['Edited block CS 3103 schedule', 'Nov 24'],
      ['Added exam IT 220', 'Nov 23'],
    ];

    return AdminDesktopUI.panel(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          AdminDesktopUI.title('Recent Activity'),
          const SizedBox(height: 20),
          for (final activity in activities) ...[
            Padding(
              padding:
                  const EdgeInsets.symmetric(
                vertical: 18,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      activity[0],
                      style: AdminDesktopUI.style(14),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    activity[1],
                    style: AdminDesktopUI.style(
                      13,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ),
            _divider(),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminDesktopShell(
      section: 'Profile',
      approvalCount:
          AdminApprovalsScreen.pendingCount,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TextButton(
                onPressed: () =>
                    Navigator.pop(context),
                child: Text(
                  'Home',
                  style: AdminDesktopUI.style(
                    16,
                    color: primary,
                  ),
                ),
              ),
              Text(
                ' / ',
                style: AdminDesktopUI.style(
                  16,
                  color: muted,
                ),
              ),
              Text(
                'Administrator Profile',
                style: AdminDesktopUI.style(
                  16,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Administrator Profile',
            style: AdminDesktopUI.style(
              44,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 28),
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 55,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    _personalInformation(),
                    const SizedBox(height: 26),
                    ElevatedButton(
                      onPressed: () {
                        showAdminSignOutDialog(
                          context,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFC77474),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize:
                            const Size(112, 40),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Sign Out',
                        style: AdminDesktopUI.style(
                          14,
                          color: Colors.white,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 45,
                child: Column(
                  children: [
                    _securityPanel(),
                    const SizedBox(height: 26),
                    _recentActivity(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
