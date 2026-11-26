
import 'package:flutter/material.dart';
import 'admin_approvals_screen.dart';

class AdminUserReport {
  final String id;
  final String concern;
  final String room;
  final String reporter;
  final String role;
  final String date;

  String status;
  String note;

  final Map<String, String> history;

  AdminUserReport({
    required this.id,
    required this.concern,
    required this.room,
    required this.reporter,
    required this.role,
    required this.date,
    required this.status,
    this.note = '',
    Map<String, String>? history,
  }) : history = history ?? {};
}

class AdminReportsScreen extends StatefulWidget {
  final String initialFilter;

  const AdminReportsScreen({
    super.key,
    this.initialFilter = 'All',
  });

  static final List<AdminUserReport> reports = [
    AdminUserReport(
      id: 'RR-2026-0142',
      concern: 'Projector not turning on',
      room: 'CICS 401',
      reporter: 'Yela Cueto',
      role: 'Student',
      date: 'Nov 21',
      status: 'Under Review',
      history: {
        'Submitted': 'Nov 21 · 9:10 AM',
        'Under Review': 'Nov 21 · 2:30 PM',
      },
    ),
    AdminUserReport(
      id: 'RR-2026-0141',
      concern: 'Lights flickering',
      room: 'CICS 305',
      reporter: 'Mr. Manalo',
      role: 'Faculty',
      date: 'Nov 20',
      status: 'In Progress',
    ),
    AdminUserReport(
      id: 'RR-2026-0143',
      concern: 'Torn blinds',
      room: 'Lab 1',
      reporter: 'Ana Lim',
      role: 'Student',
      date: 'Nov 23',
      status: 'Submitted',
    ),
    AdminUserReport(
      id: 'RR-2026-0144',
      concern: 'Loose table',
      room: 'CICS 201',
      reporter: 'Marco Dela Cruz',
      role: 'Student',
      date: 'Nov 22',
      status: 'Submitted',
    ),
    AdminUserReport(
      id: 'RR-2026-0145',
      concern: 'Account issue',
      room: '—',
      reporter: 'Ana Lim',
      role: 'Student',
      date: 'Nov 22',
      status: 'Submitted',
    ),
    AdminUserReport(
      id: 'RR-2026-0139',
      concern: 'Damaged chair',
      room: 'Lab 2',
      reporter: 'Marco Dela Cruz',
      role: 'Student',
      date: 'Nov 12',
      status: 'Resolved',
    ),
    AdminUserReport(
      id: 'RR-2026-0138',
      concern: 'Aircon too loud',
      room: 'CICS 401',
      reporter: 'Prof. Reyes',
      role: 'Faculty',
      date: 'Nov 9',
      status: 'Resolved',
    ),
  ];

  static int get openCount => reports
      .where((r) => r.status != 'Resolved')
      .length;

  @override
  State<AdminReportsScreen> createState() =>
      _AdminReportsScreenState();
}

class _AdminReportsScreenState
    extends State<AdminReportsScreen> {
  static const statuses = [
    'Submitted',
    'Under Review',
    'In Progress',
    'Resolved',
  ];

  String _filter = 'All';
  AdminUserReport? _selected;

  String _draftStatus = 'Submitted';

  final _noteController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    _filter = widget.initialFilter;

    if (_filter == 'projector') {
      _filter = 'All';
      _openReport(
        AdminReportsScreen.reports.first,
      );
    }

    if (_filter == 'lights') {
      _filter = 'All';

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showSummary(
            AdminReportsScreen.reports[1],
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<AdminUserReport> get _filteredReports {
    return AdminReportsScreen.reports.where((r) {
      if (_filter == 'Open') {
        return r.status != 'Resolved';
      }

      if (_filter == 'Resolved') {
        return r.status == 'Resolved';
      }

      return true;
    }).toList();
  }

  void _openReport(AdminUserReport report) {
    setState(() {
      _selected = report;
      _draftStatus = report.status;
      _noteController.text = report.note;
    });
  }

  void _backToReports() {
    setState(() {
      _selected = null;
    });
  }

  // REPORT SUMMARY OVERLAY
  void _showSummary(AdminUserReport report) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(
              color: AdminDesktopUI.primary,
              width: 2,
            ),
          ),
          child: SizedBox(
            width: 640,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Report Details',
                    style: AdminDesktopUI.style(
                      24,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  AdminDesktopUI.detailRow(
                    'Concern', report.concern,
                  ),
                  AdminDesktopUI.detailRow(
                    'Room', report.room,
                  ),
                  AdminDesktopUI.detailRow(
                    'Reported by', report.reporter,
                  ),
                  AdminDesktopUI.detailRow(
                    'Date', report.date,
                  ),
                  AdminDesktopUI.detailRow(
                    'Status', report.status,
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: AdminDesktopUI.button(
                      'Close',
                      () => Navigator.pop(
                        dialogContext,
                      ),
                      filled: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // REPORT STATUS SELECTOR OVERLAY
  Future<void> _selectStatus() async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(12),
            side: const BorderSide(
              color: AdminDesktopUI.primary,
              width: 2,
            ),
          ),
          child: SizedBox(
            width: 288,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select status',
                    style: AdminDesktopUI.style(
                      20,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final status in statuses)
                    Padding(
                      padding:
                          const EdgeInsets.only(
                        bottom: 10,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: AdminDesktopUI.button(
                          status,
                          () => Navigator.pop(
                            dialogContext,
                            status,
                          ),
                          filled:
                              status == _draftStatus,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (mounted && result != null) {
      setState(() {
        _draftStatus = result;
      });
    }
  }

  void _saveUpdate() {
    final report = _selected;

    if (report == null) return;

    setState(() {
      if (report.status != _draftStatus) {
        final now = DateTime.now();

        final formattedTime =
            TimeOfDay.fromDateTime(now)
                .format(context);

        report.history[_draftStatus] =
            '${now.month}/${now.day}/${now.year}'
            ' · $formattedTime';
      }

      report.status = _draftStatus;
      report.note =
          _noteController.text.trim();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Report status updated. (Demo)',
        ),
        backgroundColor: AdminDesktopUI.primary,
      ),
    );
  }

  // ALL, OPEN, RESOLVED REPORTS
  Widget _reportsPage() {
    final reports = _filteredReports;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'User Reports',
          style: AdminDesktopUI.style(
            44,
            weight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            for (final filter in [
              'All',
              'Open',
              'Resolved',
            ]) ...[
              AdminDesktopUI.button(
                filter,
                () {
                  setState(() {
                    _filter = filter;
                  });
                },
                filled: _filter == filter,
              ),
              const SizedBox(width: 12),
            ],
          ],
        ),
        const SizedBox(height: 24),
        AdminDesktopUI.table(
          [
            'Concern',
            'Room',
            'Reported By',
            'Date',
            'Status',
            'Action',
          ],
          reports.map((report) {
            return [
              AdminDesktopUI.cell(
                report.concern,
                bold: true,
              ),
              AdminDesktopUI.cell(report.room),
              AdminDesktopUI.cell(
                report.reporter,
              ),
              AdminDesktopUI.cell(report.date),
              AdminDesktopUI.badge(
                report.status,
              ),
              AdminDesktopUI.button(
                'Open',
                () => _openReport(report),
              ),
            ];
          }).toList(),
          footer: '${reports.length} reports',
          widths: const {
            0: FlexColumnWidth(2.6),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(1.6),
            3: FlexColumnWidth(1),
            4: FlexColumnWidth(1.8),
            5: FlexColumnWidth(1.1),
          },
          rowHeight: 80,
        ),
      ],
    );
  }

  // REPORT DETAILS PANEL
  Widget _reportDetails(AdminUserReport report) {
    return AdminDesktopUI.panel(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          AdminDesktopUI.title('Report Details'),
          const SizedBox(height: 15),
          AdminDesktopUI.detailRow(
            'Concern', report.concern,
          ),
          AdminDesktopUI.detailRow(
            'Room', report.room,
          ),
          AdminDesktopUI.detailRow(
            'Reported by',
            '${report.reporter} — ${report.role}',
          ),
          AdminDesktopUI.detailRow(
            'Date',
            '${report.date.replaceFirst('Nov', 'November')}, 2026',
          ),
          if (report.note.isNotEmpty)
            AdminDesktopUI.detailRow(
              'Latest note',
              report.note,
            ),
        ],
      ),
    );
  }

  // REPORT STATUS HISTORY
  Widget _historyPanel(AdminUserReport report) {
    final currentIndex =
        statuses.indexOf(report.status);

    return AdminDesktopUI.panel(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          AdminDesktopUI.title('Status History'),
          const SizedBox(height: 26),
          for (int i = 0; i < statuses.length; i++)
            Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i <= currentIndex
                              ? AdminDesktopUI.primary
                              : const Color(0xFFC4DDE8),
                        ),
                      ),
                      if (i != statuses.length - 1)
                        Container(
                          width: 1.5,
                          height: 70,
                          color:
                              const Color(0xFFC4DDE8),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.only(
                      bottom: 30,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          statuses[i],
                          style:
                              AdminDesktopUI.style(
                            16,
                            color: i <= currentIndex
                                ? AdminDesktopUI.dark
                                : AdminDesktopUI.muted,
                            weight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          report.history[statuses[i]] ??
                              (i <= currentIndex
                                  ? 'Recorded'
                                  : 'Pending'),
                          style:
                              AdminDesktopUI.style(
                            13,
                            color:
                                AdminDesktopUI.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // UPDATE STATUS PANEL
  Widget _updatePanel(AdminUserReport report) {
    return AdminDesktopUI.panel(
      Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          AdminDesktopUI.title('Update Status'),
          const SizedBox(height: 26),
          Text(
            'Status',
            style: AdminDesktopUI.style(14),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _selectStatus,
            child: InputDecorator(
              decoration:
                  AdminDesktopUI.inputDecoration(),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _draftStatus,
                      style:
                          AdminDesktopUI.style(14),
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    color: AdminDesktopUI.muted,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Note to reporter',
            style: AdminDesktopUI.style(14),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 5,
            style: AdminDesktopUI.style(14),
            decoration:
                AdminDesktopUI.inputDecoration(),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.end,
            children: [
              AdminDesktopUI.button(
                'Cancel',
                () {
                  setState(() {
                    _draftStatus = report.status;
                    _noteController.text =
                        report.note;
                  });
                },
                filled: false,
              ),
              const SizedBox(width: 12),
              AdminDesktopUI.button(
                'Save Update',
                _saveUpdate,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailPage(AdminUserReport report) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Report ${report.id}',
                style: AdminDesktopUI.style(
                  44,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            AdminDesktopUI.button(
              'View Summary',
              () => _showSummary(report),
              filled: false,
            ),
            const SizedBox(width: 12),
            AdminDesktopUI.button(
              'Back to Reports',
              _backToReports,
              filled: false,
            ),
          ],
        ),
        const SizedBox(height: 26),
        Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 55,
              child: Column(
                children: [
                  _reportDetails(report),
                  const SizedBox(height: 24),
                  _historyPanel(report),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              flex: 45,
              child: _updatePanel(report),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = _selected;

    return AdminDesktopShell(
      section: 'Reports',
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
                child: const Text('Home'),
              ),
              const Text(' / '),
              TextButton(
                onPressed: _backToReports,
                child: const Text('User Reports'),
              ),
              if (report != null)
                Text(
                  ' / ${report.id}',
                  style: AdminDesktopUI.style(
                    16,
                    weight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (report == null)
            _reportsPage()
          else
            _detailPage(report),
        ],
      ),
    );
  }
}
