
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
<<<<<<< HEAD
import '../models/announcement.dart';
import '../services/announcement_service.dart';
import '../services/supabase_config.dart';
import 'schedule_screen.dart';

=======
import 'schedule_screen.dart';

class AlertItem {
  final String title;
  final String subject;
  final String subtitle;
  final String details;
  bool isUnread;

  AlertItem({
    required this.title,
    required this.subject,
    required this.subtitle,
    required this.details,
    this.isUnread = true,
  });
}

>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({
    super.key,
    this.showEmptyState = false,
  });

  final bool showEmptyState;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  static const Color primary = Color(0xFF2B6D86);
  static const Color darkBlue = Color(0xFF17485F);
  static const Color header = Color(0xFF4385A0);
  static const Color unreadColor = Color(0xFFA5D5E1);
  static const Color newBadgeColor = Color(0xFFFBDDD9);

  bool _unreadOnly = false;

<<<<<<< HEAD
  // ANNOUNCEMENTS FROM THE DATABASE (already filtered by the student's block)
  List<Announcement> _alerts = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    if (!SupabaseConfig.isInitialized) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final items = await AnnouncementService.instance.getMyAnnouncements();
      if (!mounted) return;
      setState(() {
        _alerts = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load notifications. Please try again.';
        _isLoading = false;
      });
    }
  }

  // Mark as read on screen immediately, then save it so it stays read.
  Future<void> _markRead(Announcement alert) async {
    if (!alert.isUnread) return;
    setState(() {
      alert.isUnread = false;
    });
    try {
      await AnnouncementService.instance.markRead(alert.id);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        alert.isUnread = true;
      });
    }
  }

  List<Announcement> get _visibleAlerts {
=======
  // SAMPLE NOTIFICATIONS
  final List<AlertItem> _alerts = [
    AlertItem(
      title: 'Room changed',
      subject: 'IT 331',
      subtitle: 'Lab 1 → Lab 2, at 1:00 PM',
      details: 'From Lab 1 to Lab 2, at 1:00 to 4:00 PM',
      isUnread: true,
    ),
    AlertItem(
      title: 'Class cancelled',
      subject: 'MATH 408',
      subtitle: 'Wed Nov 25 · Prof. Macalalad',
      details:
          'Your MATH 408 class on Wednesday, November 25, '
          'has been cancelled.',
      isUnread: false,
    ),
  ];

  List<AlertItem> get _visibleAlerts {
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    if (widget.showEmptyState) {
      return [];
    }

    if (_unreadOnly) {
      return _alerts
          .where((alert) => alert.isUnread)
          .toList();
    }

    return _alerts;
  }

  // ALL AND UNREAD BUTTONS
  Widget _filterButton({
    required String title,
    required bool selected,
    required double width,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: 37,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? darkBlue : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? darkBlue : header,
          ),
        ),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : darkBlue,
          ),
        ),
      ),
    );
  }

  // NOTIFICATION DETAILS POP-UP
<<<<<<< HEAD
  void _showAlertDetails(Announcement alert) {
    _markRead(alert);
=======
  void _showAlertDetails(AlertItem alert) {
    setState(() {
      alert.isUnread = false;
    });
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c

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
                  alert.title,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: darkBlue,
                  ),
                ),

                Text(
                  alert.subject,
                  style: GoogleFonts.poppins(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  alert.details,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: darkBlue,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 40),

                // OPEN SCHEDULE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 43,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const ScheduleScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkBlue,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Open Schedule',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // CLOSE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 43,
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
                            BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Close',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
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

  // NOTIFICATION CARD
<<<<<<< HEAD
  Widget _alertCard(Announcement alert) {
=======
  Widget _alertCard(AlertItem alert) {
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Material(
        color: alert.isUnread
            ? unreadColor
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(19),
          side: const BorderSide(
            color: header,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            _showAlertDetails(alert);
          },
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              minHeight: 75,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${alert.title} · ${alert.subject}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: darkBlue,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        alert.subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                ),

                if (alert.isUnread) ...[
                  const SizedBox(width: 6),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: newBadgeColor,
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: Text(
                      'New',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: const Color(0xFF914D36),
                      ),
                    ),
                  ),
                ],

                const SizedBox(width: 16),

                const Icon(
                  Icons.arrow_forward,
                  color: header,
                  size: 25,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // EMPTY NOTIFICATION STATE
  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 190),
      child: Center(
        child: Column(
          children: [
            Text(
              'No notifications yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: darkBlue,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              'Room changes and schedule updates '
              'will appear here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: darkBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleAlerts = _visibleAlerts;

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
                      'Alerts',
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
                      // TITLE
                      Text(
                        'Alert',
                        style: GoogleFonts.poppins(
                          fontSize: 64,
                          fontWeight: FontWeight.w800,
                          color: primary,
                          height: 1.05,
                        ),
                      ),

                      Text(
                        'Notification',
                        style: GoogleFonts.poppins(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: darkBlue,
                          height: 1.05,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // FILTER BUTTONS
                      Row(
                        children: [
                          _filterButton(
                            title: 'All',
                            selected: !_unreadOnly,
                            width: 80,
                            onTap: () {
                              setState(() {
                                _unreadOnly = false;
                              });
                            },
                          ),

                          const SizedBox(width: 14),

                          _filterButton(
                            title: 'Unread',
                            selected: _unreadOnly,
                            width: 115,
                            onTap: () {
                              setState(() {
                                _unreadOnly = true;
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // NOTIFICATION LIST
<<<<<<< HEAD
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.only(top: 120),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: darkBlue,
                            ),
                          ),
                        )
                      else if (_loadError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 120),
                          child: Center(
                            child: Column(
                              children: [
                                Text(
                                  _loadError!,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: darkBlue,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: _loadAlerts,
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (visibleAlerts.isEmpty)
=======
                      if (visibleAlerts.isEmpty)
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
                        _emptyState()
                      else
                        ...visibleAlerts.map(_alertCard),

                      const SizedBox(height: 20),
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
