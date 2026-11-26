import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'schedule_screen.dart';
import 'alerts_screen.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() =>
      _HelpSupportScreenState();
}

class _HelpSupportScreenState
    extends State<HelpSupportScreen> {
  static const Color primary = Color(0xFF2B6D86);
  static const Color darkBlue = Color(0xFF17485F);
  static const Color header = Color(0xFF4385A0);
  static const Color red = Color(0xFF921C16);

  String _selectedOption = 'classroom';

  // SHOW MESSAGE
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primary,
      ),
    );
  }

  // DIALOG BUTTON
  Widget _dialogButton({
    required String title,
    required VoidCallback onPressed,
    Color color = darkBlue,
    bool outlined = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              outlined ? Colors.white : color,
          foregroundColor:
              outlined ? darkBlue : Colors.white,
          elevation: 3,
          side: outlined
              ? const BorderSide(color: darkBlue)
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // INFORMATION DIALOG
  void _showInfoDialog({
    required String title,
    required String description,
    required String buttonText,
    required VoidCallback onAction,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      barrierDismissible: false,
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
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  description,
                  textAlign: TextAlign.justify,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: darkBlue,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 24),

                _dialogButton(
                  title: buttonText,
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    onAction();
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

  // FIND CLASSROOM
  void _showClassroomHelp() {
    _showInfoDialog(
      title: 'How do I find my classroom?',
      description:
          'Open the Rooms tab, then search your class code. '
          'Your room, date and time appear on the class card. '
          'Tap Schedule to see all your classes for the day.',
      buttonText: 'Open Schedule',
onAction: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ScheduleScreen(),
    ),
  );
},
    );
  }

  // ROOM CHANGES
  void _showRoomChangesHelp() {
    _showInfoDialog(
      title: 'How are room changes announced?',
      description:
          'When a room changes, affected students are '
          'notified right away and the update appears '
          'in the Alerts tab. The class card also shows '
          'the new room.',
      buttonText: 'Go to Alerts',
      onAction: () {
        Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const AlertsScreen(),
  ),
);
      },
    );
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 12,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFF67A9C4),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      errorStyle: GoogleFonts.poppins(
        fontSize: 10,
        color: Colors.red,
      ),
    );
  }

  // FORM LABEL
  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: darkBlue,
        ),
      ),
    );
  }

  // REPORT AND CONTACT FORMS
  Future<void> _showSupportForm({
    required bool isReport,
  }) async {
    final formKey = GlobalKey<FormState>();

    String message = '';

    final List<String> options = isReport
    ? [
        'Safety concern',
        'Wrong or missing room info',
        'Harassment or bullying',
        'Facility problem (equipment, cleanliness)',
        'Schedule conflict',
        'Other',
      ]
    : [
        'Account issue',
        "Can't find my classroom",
        'Room change not received',
        'Notification problem',
        'App bug or error',
        'Feedback or suggestion',
        'Other',
      ];

    String selectedTopic = options.first;

    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(26),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        isReport
                            ? 'Report a concern'
                            : 'Contact Support',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: darkBlue,
                        ),
                      ),

                      const SizedBox(height: 14),

                      _fieldLabel(
                        isReport
                            ? 'Type of concern'
                            : 'Topic',
                      ),

                      // DROPDOWN
                      DropdownButtonFormField<String>(
                        initialValue: selectedTopic,
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        decoration: _inputDecoration(),
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: darkBlue,
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: darkBlue,
                        ),
                        items: options.map((option) {
                          return DropdownMenuItem<String>(
                            value: option,
                            child: Text(
                              option,
                               overflow: TextOverflow.ellipsis,
                          ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value == null) return;

                          setDialogState(() {
                            selectedTopic = value;
                          });
                        },
                      ),

                      const SizedBox(height: 14),

                      _fieldLabel(
                        isReport ? 'Details' : 'Message',
                      ),

                      // MESSAGE FIELD
                      TextFormField(
                        maxLines: isReport ? 5 : 4,
                        onChanged: (value) {
                          message = value;
                        },
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: darkBlue,
                        ),
                        decoration: _inputDecoration(),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return isReport
                                ? 'Please enter concern details'
                                : 'Please enter your message';
                          }

                          return null;
                        },
                      ),

                      if (!isReport) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Our team will reply to you by email.',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: darkBlue,
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      // SUBMIT BUTTON
                      _dialogButton(
                        title: isReport
                            ? 'Submit report'
                            : 'Send message',
                        color: isReport ? red : darkBlue,
                        onPressed: () {
                          FocusScope.of(context).unfocus();

                          if (!formKey.currentState!
                              .validate()) {
                            return;
                          }

                          // DEMO SUBMISSION ONLY
                          debugPrint(
                            'Demo topic: $selectedTopic; '
                            'message length: ${message.length}',
                          );

                          Navigator.pop(
                            dialogContext,
                            true,
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      // CLOSE BUTTON
                      _dialogButton(
                        title: 'Close',
                        outlined: true,
                        onPressed: () {
                          Navigator.pop(
                            dialogContext,
                            false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted) return;

    if (result == true) {
      _showMessage(
        isReport
            ? 'Report submitted successfully! (Demo)'
            : 'Message sent successfully! (Demo)',
      );
    }
  }

  // HELP OPTION CARD
  Widget _helpOption({
    required String title,
    required String option,
    required VoidCallback onTap,
  }) {
    final bool highlighted =
        _selectedOption == option;

    return Material(
      color: highlighted
          ? const Color(0xFFA5D5E1)
          : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(
          color: header,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () {
          setState(() {
            _selectedOption = option;
          });

          onTap();
        },
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            minHeight: 60,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 14,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: darkBlue,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              const Icon(
                Icons.arrow_forward,
                size: 21,
                color: header,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),

                    Text(
                      'Help and support',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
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
                      Text(
                        'Help &',
                        style: GoogleFonts.poppins(
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                          color: primary,
                          height: 1.05,
                        ),
                      ),

                      Text(
                        'Support',
                        style: GoogleFonts.poppins(
                          fontSize: 56,
                          fontWeight: FontWeight.w800,
                          color: darkBlue,
                          height: 1.05,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // FIND CLASSROOM
                      _helpOption(
                        title:
                            'How do I find my classroom?',
                        option: 'classroom',
                        onTap: _showClassroomHelp,
                      ),

                      const SizedBox(height: 14),

                      // ROOM CHANGES
                      _helpOption(
                        title:
                            'How are room changes announced?',
                        option: 'roomChanges',
                        onTap: _showRoomChangesHelp,
                      ),

                      const SizedBox(height: 14),

                      // REPORT CONCERN
                      _helpOption(
                        title:
                            'How do I report a concern?',
                        option: 'report',
                        onTap: () {
                          _showSupportForm(
                            isReport: true,
                          );
                        },
                      ),

                      const SizedBox(height: 36),

                      // CONTACT SUPPORT
                      Center(
                        child: SizedBox(
                          width: 260,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () {
                              _showSupportForm(
                                isReport: false,
                              );
                            },
                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFD9F3FA),
                              foregroundColor: darkBlue,
                              elevation: 3,
                              side: const BorderSide(
                                color: primary,
                                width: 1.5,
                              ),
                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              'Contact Support',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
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
