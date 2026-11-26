import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  final List<bool> preferences;

  const NotificationPreferencesScreen({
    super.key,
    this.preferences = const [
      true,
      true,
      true,
      true,
      false,
    ],
  });

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  static const Color primary = Color(0xFF2B6D86);
  static const Color darkBlue = Color(0xFF17485F);
  static const Color header = Color(0xFF4385A0);

  // DEFAULT NOTIFICATION SETTINGS
 late bool _pushNotifications;
late bool _roomChanges;
late bool _scheduleAdjustments;
late bool _announcements;
late bool _reportStatusUpdates;

late List<bool> _savedPreferences;

@override
void initState() {
  super.initState();

  _savedPreferences = List<bool>.from(
    widget.preferences,
  );

  _pushNotifications = _savedPreferences[0];
  _roomChanges = _savedPreferences[1];
  _scheduleAdjustments = _savedPreferences[2];
  _announcements = _savedPreferences[3];
  _reportStatusUpdates = _savedPreferences[4];
}

  List<bool> get _currentPreferences => [
        _pushNotifications,
        _roomChanges,
        _scheduleAdjustments,
        _announcements,
        _reportStatusUpdates,
      ];

  bool get _hasUnsavedChanges {
    for (int i = 0; i < _savedPreferences.length; i++) {
      if (_savedPreferences[i] != _currentPreferences[i]) {
        return true;
      }
    }
    return false;
  }

  // SAVE PREFERENCES
  void _saveChanges() {
    setState(() {
      _savedPreferences = List<bool>.from(
        _currentPreferences,
      );
    });

    _showPreferencesDialog(isSaved: true);
  }

  // CANCEL OR BACK
  void _cancelChanges() {
    if (_hasUnsavedChanges) {
      _showPreferencesDialog(isSaved: false);
    } else {
      Navigator.pop(context, _savedPreferences);
    }
  }

  // SUCCESS AND DISCARD DIALOGS
  void _showPreferencesDialog({
    required bool isSaved,
  }) {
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
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  isSaved
                      ? 'Preferences saved'
                      : 'Discard changes?',
                  style: GoogleFonts.poppins(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  isSaved
                      ? 'Your notification choices are updated. '
                          'They apply to new alerts only.'
                      : 'You have unsaved changes to your '
                          'notification preferences.',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 28),

                // BACK TO PROFILE
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);

                      Navigator.pop(
                        context,
                        _savedPreferences,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isSaved
                          ? darkBlue
                          : const Color(0xFF921C16),
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      'Back to profile',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // CLOSE DIALOG
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: darkBlue,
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

  // NOTIFICATION SETTING CARD
  Widget _notificationCard({
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 60,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: header,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  description,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: primary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          Semantics(
            label: title,
            toggled: value,
            child: GestureDetector(
              onTap: () => onChanged(!value),
              child: AnimatedContainer(
                duration: const Duration(
                  milliseconds: 180,
                ),
                width: 49,
                height: 23,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: value
                      ? darkBlue
                      : const Color(0xFF7899A9),
                  borderRadius:
                      BorderRadius.circular(30),
                ),
                child: AnimatedAlign(
                  duration: const Duration(
                    milliseconds: 180,
                  ),
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    width: 17,
                    height: 17,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SECTION TITLE
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: darkBlue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
  canPop: false,
  onPopInvokedWithResult: (didPop, result) {
    if (!didPop) {
      _cancelChanges();
    }
  },
  child: Scaffold(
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
                    horizontal: 8,
                  ),
                  decoration: const BoxDecoration(
                    color: header,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(26),
                      bottomRight: Radius.circular(26),
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _cancelChanges,
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),

                      Expanded(
                        child: Text(
                          'Notification Preferences',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // MAIN CONTENT
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 18,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Notification',
                            style: GoogleFonts.poppins(
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              color: primary,
                              height: 1.05,
                            ),
                          ),
                        ),

                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Preferences',
                            style: GoogleFonts.poppins(
                              fontSize: 52,
                              fontWeight: FontWeight.w800,
                              color: darkBlue,
                              height: 1.05,
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        // PUSH NOTIFICATIONS
                        _notificationCard(
                          title: 'Push notifications',
                          description:
                              'Receive alerts on this device',
                          value: _pushNotifications,
                          onChanged: (value) {
                            setState(() {
                              _pushNotifications = value;
                            });
                          },
                        ),

                        const SizedBox(height: 18),

                        _sectionTitle('SCHEDULE UPDATES'),

                        const SizedBox(height: 8),

                        // ROOM CHANGES
                        _notificationCard(
                          title: 'Room changes',
                          description:
                              'When a class moves to another room',
                          value: _roomChanges,
                          onChanged: (value) {
                            setState(() {
                              _roomChanges = value;
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        // SCHEDULE ADJUSTMENTS
                        _notificationCard(
                          title: 'Schedule adjustments',
                          description:
                              'Time or day changes to your block',
                          value: _scheduleAdjustments,
                          onChanged: (value) {
                            setState(() {
                              _scheduleAdjustments = value;
                            });
                          },
                        ),

                        const SizedBox(height: 18),

                        _sectionTitle('OTHER'),

                        const SizedBox(height: 12),

                        // ANNOUNCEMENTS
                        _notificationCard(
                          title: 'Announcements',
                          description:
                              'Room-related notices from the college',
                          value: _announcements,
                          onChanged: (value) {
                            setState(() {
                              _announcements = value;
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        // REPORT STATUS UPDATES
                        _notificationCard(
                          title: 'Report status updates',
                          description:
                              'Progress on concerns you sent in Help',
                          value: _reportStatusUpdates,
                          onChanged: (value) {
                            setState(() {
                              _reportStatusUpdates = value;
                            });
                          },
                        ),

                        const SizedBox(height: 30),

                        // SAVE CHANGES BUTTON
                        Center(
                          child: SizedBox(
                            width: 270,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: _saveChanges,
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
                                'Save changes',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // CANCEL BUTTON
                        Center(
                          child: SizedBox(
                            width: 270,
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _cancelChanges,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFFD9F3FA),
                                foregroundColor: primary,
                                elevation: 3,
                                side: const BorderSide(
                                  color: primary,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(30),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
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
      ),
    );
  }
}
