
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'faculty_rooms_screen.dart';

class FacultyHelpSupportScreen extends StatefulWidget {
  const FacultyHelpSupportScreen({super.key});

  @override
  State<FacultyHelpSupportScreen> createState() =>
      _FacultyHelpSupportScreenState();
}

class _FacultyHelpSupportScreenState
    extends State<FacultyHelpSupportScreen> {
  static const primary = Color(0xFF2B6D86);
  static const darkBlue = Color(0xFF17485F);
  static const header = Color(0xFF4385A0);
  static const red = Color(0xFF901C13);

  int _selectedFaq = 0;

  TextStyle _style(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = darkBlue,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primary,
      ),
    );
  }

  // OPEN ROOMS
  void _openRooms() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const FacultyRoomsScreen(),
      ),
    );
  }

  // VIEW BOOKINGS
  void _openBookings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const FacultyRoomsScreen(
          initialPage: 'bookings',
        ),
      ),
    );
  }

  // REUSABLE BUTTON
  Widget _button(
    String title,
    VoidCallback onTap, {
    bool outlined = false,
    Color color = darkBlue,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              outlined ? Colors.white : color,
          foregroundColor:
              outlined ? darkBlue : Colors.white,
          elevation: 3,
          side: BorderSide(
            color: outlined ? header : color,
          ),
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

  // FAQ DETAILS POP-UP
  void _showFaq({
    required String title,
    required String message,
    required String action,
    required VoidCallback onAction,
  }) {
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
                  title,
                  style: _style(
                    22,
                    weight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  message,
                  style: _style(13).copyWith(
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 25),

                _button(
                  action,
                  () {
                    Navigator.pop(dialogContext);
                    onAction();
                  },
                ),

                const SizedBox(height: 12),

                _button(
                  'Close',
                  () {
                    Navigator.pop(dialogContext);
                  },
                  outlined: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // FAQ 1
  void _showScheduleHelp() {
    _showFaq(
      title: 'How do I schedule a classroom?',
      message:
          'Open the Rooms tab and tap a room. '
          'Choose your date and time, then confirm '
          'your booking.',
      action: 'Open Room',
      onAction: _openRooms,
    );
  }

  // FAQ 2
  void _showConflictHelp() {
    _showFaq(
      title: 'Why is my request in conflict?',
      message:
          'Another class or activity already uses '
          'that room at the same time. Open the '
          'room tab again and pick a new room '
          'and time.',
      action: 'View Bookings',
      onAction: _openBookings,
    );
  }

  // FAQ 3
  void _showUrgentHelp() {
    _showFaq(
      title: 'Who do I contact for urgent issues?',
      message:
          'If a room or its equipment is unavailable, '
          'tap Contact Support and choose '
          'Urgent room issue.',
      action: 'Contact Support',
      onAction: () {
        _showSupportForm(isReport: false);
      },
    );
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: header),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  // CONTACT SUPPORT AND REPORT CONCERN
  void _showSupportForm({
    required bool isReport,
  }) {
    final topics = isReport
        ? [
            'Safety concern',
            'Wrong or missing room info',
            'Harassment or bullying',
            'Facility problem',
            'Schedule conflict',
            'Other',
          ]
        : [
            'Urgent room issue',
            'Room booking issue',
            'Schedule conflict',
            'Equipment problem',
            'Account issue',
            'App bug or error',
            'Feedback or suggestion',
            'Other',
          ];

    String selectedTopic = topics.first;
    String message = '';

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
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
                        style: _style(
                          22,
                          weight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        isReport
                            ? 'Type of concern'
                            : 'Topic',
                        style: _style(12),
                      ),

                      const SizedBox(height: 6),

                      DropdownButtonFormField<String>(
                        initialValue: selectedTopic,
                        isExpanded: true,
                        dropdownColor: Colors.white,
                        decoration: _inputDecoration(),
                        style: _style(11),
                        items: topics.map((topic) {
                          return DropdownMenuItem(
                            value: topic,
                            child: Text(topic),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedTopic = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 14),

                      Text(
                        isReport
                            ? 'Details'
                            : 'Message',
                        style: _style(12),
                      ),

                      const SizedBox(height: 6),

                      TextFormField(
                        maxLines: 5,
                        style: _style(12),
                        decoration: _inputDecoration(),
                        onChanged: (value) {
                          message = value;
                        },
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return isReport
                                ? 'Please enter details.'
                                : 'Please enter a message.';
                          }

                          return null;
                        },
                      ),

                      if (!isReport) ...[
                        const SizedBox(height: 8),

                        Text(
                          'Our team will reply to you '
                          'by email.',
                          style: _style(11),
                        ),
                      ],

                      const SizedBox(height: 24),

                      _button(
                        isReport
                            ? 'Submit report'
                            : 'Send message',
                        () {
                          if (!formKey.currentState!
                              .validate()) {
                            return;
                          }

                          final submittedMessage =
                              message.trim();

                          if (submittedMessage.isEmpty) {
                            return;
                          }

                          Navigator.pop(dialogContext);

                          _showMessage(
                            isReport
                                ? 'Report submitted '
                                  'successfully! (Demo)'
                                : 'Message sent '
                                  'successfully! (Demo)',
                          );
                        },
                        color:
                            isReport ? red : darkBlue,
                      ),

                      const SizedBox(height: 12),

                      _button(
                        'Close',
                        () {
                          Navigator.pop(dialogContext);
                        },
                        outlined: true,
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
  }

  // FAQ CARD
  Widget _faqCard({
    required int index,
    required String title,
    required VoidCallback onTap,
  }) {
    final selected = _selectedFaq == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: selected
            ? const Color(0xFFA5D5E1)
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(
            color: header,
            width: 1.3,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedFaq = index;
            });

            onTap();
          },
          child: Container(
            constraints: const BoxConstraints(
              minHeight: 62,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 17,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: _style(
                      13,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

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
                      style: _style(
                        18,
                        color: Colors.white,
                        weight: FontWeight.w600,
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
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Help &',
                        style: _style(
                          56,
                          color: primary,
                          weight: FontWeight.w800,
                        ).copyWith(height: 1.05),
                      ),

                      Text(
                        'Support',
                        style: _style(
                          56,
                          weight: FontWeight.w800,
                        ).copyWith(height: 1.05),
                      ),

                      const SizedBox(height: 36),

                      _faqCard(
                        index: 0,
                        title:
                            'How do I schedule a classroom?',
                        onTap: _showScheduleHelp,
                      ),

                      _faqCard(
                        index: 1,
                        title:
                            'Why is my request in conflict?',
                        onTap: _showConflictHelp,
                      ),

                      _faqCard(
                        index: 2,
                        title:
                            'Who do I contact for urgent issues?',
                        onTap: _showUrgentHelp,
                      ),

                      const SizedBox(height: 24),

                      Center(
                        child: SizedBox(
                          width: 265,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () {
                              _showSupportForm(
                                isReport: true,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFD8F3FA),
                              foregroundColor: primary,
                              elevation: 3,
                              side: const BorderSide(
                                color: primary,
                                width: 1.3,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(30),
                              ),
                            ),
                            child: Text(
                              'Report concern',
                              style: _style(
                                14,
                                color: primary,
                                weight: FontWeight.w600,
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
