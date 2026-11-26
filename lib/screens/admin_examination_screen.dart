import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_profile_screen.dart';
import 'admin_approvals_screen.dart';
import 'admin_selectors.dart';

class AdminExam {
  String subject;
  String block;
  DateTime date;
  String room;
  String proctor;
  int start;
  int end;

  AdminExam(
    this.subject,
    this.block,
    this.date,
    this.room,
    this.proctor,
    this.start,
    this.end,
  );
}

class AdminExaminationScreen extends StatefulWidget {
  final String initialPage;

  const AdminExaminationScreen({
    super.key,
    this.initialPage = 'all',
  });
static List<AdminExam> get examRecords =>
    List.unmodifiable(_AdminExaminationScreenState._exams);

static int get missingProctorCount =>
    examRecords.where(
      (exam) => exam.proctor == 'Not assigned',
    ).length;
  @override
  State<AdminExaminationScreen> createState() =>
      _AdminExaminationScreenState();
}

class _AdminExaminationScreenState
    extends State<AdminExaminationScreen> {
  static const primary = Color(0xFF2E6E8E);
  static const dark = Color(0xFF1B4B66);
  static const header = Color(0xFF3D6983);
  static const accent = Color(0xFF488AA9);
  static const border = Color(0xFF81A9BE);
  static const muted = Color(0xFF57788A);
  static const red = Color(0xFFA13232);

  String _filter = 'All Programs';
  bool _menuOpen = false;
  bool _missingOnly = false;

  DateTime _week = DateTime(2026, 12, 7);

  final subjects = [
    'IT 331 – Application Development',
    'IT 321 – HCI',
    'IT 220 – Networking',
    'GEd – Ethics',
    'CS 301 – Algorithms',
    'CS 205 – Data Structures',
    'IT 110 – Intro to Computing',
  ];

  final rooms = [
    'CICS 101',
    'CICS 102',
    'CICS 103',
    'CICS 104',
    'CICS 105',
    'CICS 106',
    'CICS 201',
    'CICS 202',
    'CICS 305',
    'CICS 401',
    'LAB 1',
    'LAB 2',
    'LAB 3',
    'LAB 4',
    'LAB 5',
    'LAB 6',
    'Physics Lab',
    'SMART Room',
    'EDL',
    'ITL',
    'CICS 501',
    'CICS 502',
    'CICS 503',
    'CICS 504',
    'CICS 505',
    'CICS 506',
  ];

  final proctors = [
    'Not assigned',
    'Mr. Manalo',
    'Prof. Reyes',
    'Prof. Lim',
    'Prof. Cruz',
    'Prof. Santos',
  ];

  static final List<AdminExam> _exams = [
    AdminExam(
      'IT 331 – Application Development',
      'CS 3103',
      DateTime(2026, 12, 7),
      'CICS 401',
      'Mr. Manalo',
      480,
      570,
    ),
    AdminExam(
      'IT 321 – HCI',
      'IT 3201',
      DateTime(2026, 12, 7),
      'LAB 1',
      'Not assigned',
      600,
      690,
    ),
    AdminExam(
      'IT 220 – Networking',
      'IT 3202',
      DateTime(2026, 12, 10),
      'LAB 2',
      'Prof. Reyes',
      780,
      870,
    ),
    AdminExam(
      'GEd – Ethics',
      'CS 3101',
      DateTime(2026, 12, 11),
      'CICS 201',
      'Prof. Lim',
      540,
      630,
    ),
    AdminExam(
      'CS 301 – Algorithms',
      'CS 3102',
      DateTime(2026, 12, 11),
      'CICS 401',
      'Not assigned',
      780,
      870,
    ),
    AdminExam(
      'CS 205 – Data Structures',
      'CS 2101',
      DateTime(2026, 12, 12),
      'LAB 2',
      'Prof. Cruz',
      480,
      570,
    ),
    AdminExam(
      'IT 110 – Intro to Computing',
      'IT 1201',
      DateTime(2026, 12, 12),
      'CICS 305',
      'Prof. Santos',
      600,
      690,
    ),
  ];

  @override
  void initState() {
    super.initState();

    if (widget.initialPage == 'missing') {
      _missingOnly = true;
    }

    if (widget.initialPage == 'add') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showExamForm();
      });
    }
  }

  bool _sameDate(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  List<AdminExam> get _weekExams {
    final end = _week.add(const Duration(days: 7));

    final result = _exams.where((exam) {
      return !exam.date.isBefore(_week) &&
          exam.date.isBefore(end);
    }).toList();

    result.sort((a, b) {
      final comparison = a.date.compareTo(b.date);

      return comparison == 0
          ? a.start.compareTo(b.start)
          : comparison;
    });

    return result;
  }

  List<AdminExam> get _filteredExams {
    return _weekExams.where((exam) {
      final matchesProgram =
          _filter == 'All Programs' ||
              exam.block.startsWith(_filter);

      final matchesProctor =
          !_missingOnly ||
              exam.proctor == 'Not assigned';

      return matchesProgram && matchesProctor;
    }).toList();
  }

  TextStyle _style(
    double size, {
    Color color = dark,
    FontWeight weight = FontWeight.w400,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      color: color,
      fontWeight: weight,
    );
  }

  String _time(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final displayHour =
        hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:'
        '${minute.toString().padLeft(2, '0')} '
        '${hour < 12 ? 'AM' : 'PM'}';
  }

  String _shortDate(DateTime date) {
    const days = [
      'Mon', 'Tue', 'Wed', 'Thu',
      'Fri', 'Sat', 'Sun',
    ];

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${days[date.weekday - 1]} '
        '${months[date.month - 1]} ${date.day}';
  }

  String _fullDate(DateTime date) {
    const months = [
      'January', 'February', 'March',
      'April', 'May', 'June', 'July',
      'August', 'September', 'October',
      'November', 'December',
    ];

    return '${months[date.month - 1]} '
        '${date.day}, ${date.year}';
  }

  String _displaySubject(String subject) {
    if (subject ==
        'IT 331 – Application Development') {
      return 'IT 331 – Application Dev.';
    }

    return subject;
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primary,
      ),
    );
  }

  Widget _button(
    String label,
    VoidCallback? onPressed, {
    bool filled = true,
    double fontSize = 13,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor:
            filled ? dark : Colors.white,
        foregroundColor:
            filled ? Colors.white : dark,
        disabledBackgroundColor:
            const Color(0xFFD5E6EE),
        disabledForegroundColor: muted,
        elevation: 0,
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 10,
        ),
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: fontSize,
        ),
      ),
    );
  }

  Widget _panel(
    Widget child, {
    double padding = 18,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent,
          width: 1.5,
        ),
      ),
      child: child,
    );
  }

  Widget _badge(
    String label, {
    bool warning = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: warning
            ? const Color(0xFFFFEEC6)
            : const Color(0xFFDFF3EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: _style(
          11,
          color: warning
              ? const Color(0xFF805A13)
              : const Color(0xFF1B684D),
        ),
      ),
    );
  }

  // PROGRAM AND WEEK FILTERS
  Widget _filters() {
    return Row(
      children: [
        for (final filter in [
          'All Programs',
          'CS',
          'IT',
        ]) ...[
          _button(
            filter,
            () {
              setState(() {
                _filter = filter;
                _missingOnly = false;
              });
            },
            filled: _filter == filter,
          ),
          const SizedBox(width: 8),
        ],

        if (_missingOnly)
          _button(
            'Missing proctor ×',
            () {
              setState(() {
                _missingOnly = false;
              });
            },
            filled: false,
          ),

        const Spacer(),

        IconButton(
          onPressed: () {
            setState(() {
              _week = _week.subtract(
                const Duration(days: 7),
              );
            });
          },
          icon: const Icon(
            Icons.chevron_left,
            color: dark,
          ),
        ),

        Text(
          '${_shortDate(_week)} – '
          '${_shortDate(_week.add(
            const Duration(days: 6),
          ))}, ${_week.year}',
          style: _style(13),
        ),

        IconButton(
          onPressed: () {
            setState(() {
              _week = _week.add(
                const Duration(days: 7),
              );
            });
          },
          icon: const Icon(
            Icons.chevron_right,
            color: dark,
          ),
        ),
      ],
    );
  }

  Widget _tableCell(
    String text, {
    bool heading = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 12,
      ),
      child: Text(
        text,
        style: _style(
          heading ? 12 : 13,
          weight: heading
              ? FontWeight.w600
              : FontWeight.w400,
        ),
      ),
    );
  }

  // EXAMINATION TABLE
  Widget _examTable(List<AdminExam> exams) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(2.2),
          1: FlexColumnWidth(1),
          2: FlexColumnWidth(1.8),
          3: FlexColumnWidth(1),
          4: FlexColumnWidth(1.4),
          5: FlexColumnWidth(1.4),
          6: FlexColumnWidth(1),
        },
        defaultVerticalAlignment:
            TableCellVerticalAlignment.middle,
        border: const TableBorder(
          horizontalInside: BorderSide(
            color: Color(0xFFDDEAF0),
          ),
        ),
        children: [
          TableRow(
            decoration: const BoxDecoration(
              color: Color(0xFFD9E9F0),
            ),
            children: [
              for (final title in [
                'Subject',
                'Block',
                'Date and Time',
                'Room',
                'Proctor',
                'Proctor Status',
                'Action',
              ])
                _tableCell(
                  title,
                  heading: true,
                ),
            ],
          ),

          for (final exam in exams)
            TableRow(
              children: [
                SizedBox(
                  height: 90,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _tableCell(
                      _displaySubject(exam.subject),
                    ),
                  ),
                ),

                _tableCell(exam.block),

                _tableCell(
                  '${_shortDate(exam.date)} · '
                  '${_time(exam.start)}',
                ),

                _tableCell(exam.room),

                _tableCell(exam.proctor),

                Align(
                  alignment: Alignment.centerLeft,
                  child: _badge(
                    exam.proctor == 'Not assigned'
                        ? 'No Proctor'
                        : 'Set',
                    warning:
                        exam.proctor == 'Not assigned',
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Center(
                    child: _button(
                      'Edit',
                      () => _showExamForm(exam),
                      filled: false,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // EMPTY EXAMINATION STATE
  Widget _emptyState() {
    final filtered =
        _filter != 'All Programs' || _missingOnly;

    final title = _missingOnly
        ? 'No exams with missing proctors'
        : filtered
            ? 'No exams for $_filter this week'
            : 'No exams scheduled';

    return Container(
      width: double.infinity,
      height: 630,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
      ),
      child: CustomPaint(
        painter: _ExamDashedBorder(),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 52,
                  color: accent,
                ),

                const SizedBox(height: 20),

                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: _style(
                    22,
                    weight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  filtered
                      ? 'Try another program or week, '
                        'or clear the filter.'
                      : 'Add the first exam schedule '
                        'for a block.',
                  textAlign: TextAlign.center,
                  style: _style(14, color: accent),
                ),

                const SizedBox(height: 18),

                _button(
                  filtered
                      ? 'Clear filter'
                      : 'Add exam schedule',
                  () {
                    if (filtered) {
                      setState(() {
                        _filter = 'All Programs';
                        _missingOnly = false;
                      });
                    } else {
                      _showExamForm();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: _style(13),
                ),
              ),
              Text(
                value,
                style: _style(13),
              ),
            ],
          ),
        ),

        const Divider(
          height: 1,
          color: Color(0xFFDDEAF0),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: _style(
        12,
        color: accent,
        weight: FontWeight.w700,
      ),
    );
  }

  // RIGHT-SIDE SUMMARY
  Widget _summarySection(
    List<AdminExam> exams,
  ) {
    final missing = exams.where(
      (exam) => exam.proctor == 'Not assigned',
    ).toList();

    final dailyCounts = <String, int>{};

    for (final exam in exams) {
      final date = _shortDate(exam.date);

      dailyCounts[date] =
          (dailyCounts[date] ?? 0) + 1;
    }

    return Column(
      children: [
        _panel(
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _sectionTitle('THIS WEEK'),

              const SizedBox(height: 12),

              if (exams.isEmpty) ...[
                _infoRow('Exams scheduled', '0'),
                _infoRow('Missing proctor', '0'),
                _infoRow('Room conflicts', '0'),
              ] else
                for (final entry
                    in dailyCounts.entries)
                  _infoRow(
                    entry.key,
                    '${entry.value}',
                  ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        _panel(
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: 370,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                _sectionTitle(
                  exams.isEmpty
                      ? 'TIPS'
                      : 'MISSING PROCTOR',
                ),

                const SizedBox(height: 16),

                if (exams.isEmpty)
                  Text(
                    'Exam schedules are set per block. '
                    'Saved schedules will be shared '
                    'with students after backend integration.',
                    style: _style(13),
                  )
                else if (missing.isEmpty)
                  Text(
                    'All proctors are assigned.',
                    style: _style(13),
                  )
                else
                  for (final exam in missing)
                    Column(
                      children: [
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${exam.subject.split(' – ').first}'
                                  ' · ${exam.block}',
                                  style: _style(13),
                                ),
                              ),

                              InkWell(
                                onTap: () =>
                                    _showExamForm(exam),
                                child: _badge(
                                  'Assign',
                                  warning: true,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Divider(
                          height: 1,
                          color: Color(0xFFDDEAF0),
                        ),
                      ],
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _decoration({
    bool invalid = false,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: invalid ? red : border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: invalid ? red : primary,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _field(
    String label,
    Widget input,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: _style(12),
          ),

          const SizedBox(height: 6),

          input,
        ],
      ),
    );
  }

  Widget _dropdown<T>(
    String label,
    T value,
    List<T> values,
    ValueChanged<T> onChanged, {
    String Function(T)? display,
    bool invalid = false,
  }) {

if (label == 'Room') {
  return _field(
    label,
    AdminSelectors.field(
      value: '$value',
      invalid: invalid,
      onTap: () async {
        final selected =
            await AdminSelectors.selectRoom(
          context,
          selected: value as String,
          rooms: values.cast<String>(),
        );

        if (mounted && selected != null) {
          onChanged(selected as T);
        }
      },
    ),
  );
}

    return _field(
      label,
      DropdownButtonFormField<T>(
        key: ValueKey('$label-$value'),
        initialValue: value,
        isExpanded: true,
        dropdownColor: Colors.white,
        decoration: _decoration(
          invalid: invalid,
        ),
        style: _style(13),
        items: values.map((item) {
          return DropdownMenuItem<T>(
            value: item,
            child: Text(
              display?.call(item) ?? '$item',
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            onChanged(value);
          }
        },
      ),
    );
  }

  List<String> _blocks(String program) {
    final prefix =
        program == 'BS Computer Science'
            ? 'CS'
            : 'IT';

    final result = <String>[];

    final counts = prefix == 'CS'
        ? [3, 2, 3, 2]
        : [3, 3, 3, 3];

    for (int year = 1; year <= 4; year++) {
      for (int i = 1; i <= counts[year - 1]; i++) {
        result.add(
          '$prefix $year${prefix == 'CS' ? '1' : '2'}'
          '${i.toString().padLeft(2, '0')}',
        );
      }
    }

    return result;
  }

  Widget _twoFields(
    Widget first,
    Widget second,
  ) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    );
  }

  // ADD, EDIT AND ASSIGN PROCTOR FORM
  Future<void> _showExamForm([
    AdminExam? original,
  ]) async {
    const csProgram = 'BS Computer Science';
    const itProgram = 'BS Information Technology';

    String subject =
        original?.subject ?? subjects.first;

    String program =
        original?.block.startsWith('IT') == true ||
                (original == null && _filter == 'IT')
            ? itProgram
            : csProgram;

    String block = original?.block ??
        (program == csProgram
            ? 'CS 3103'
            : 'IT 3201');

    DateTime date = original?.date ?? _week;

    String room =
        original?.room ?? 'CICS 401';

    String proctor =
        original?.proctor ?? 'Mr. Manalo';

    int start = original?.start ?? 480;
    int end = original?.end ?? 570;

    String? error;

    String? checkConflict() {
      if (start >= end) {
        return 'End time must be later than start time.';
      }

      // Sample occupied room from the Figma conflict state.
      if (original == null &&
          _sameDate(date, DateTime(2026, 12, 7)) &&
          room == 'CICS 401' &&
          start < 600 &&
          end > 510) {
        return 'CICS 401 is occupied by CS 3101 '
            'from 8:30 AM to 10:00 AM. '
            'Select another room or time. '
            'Your other entries are preserved.';
      }

      for (final exam in _exams) {
        if (identical(exam, original)) continue;

        if (!_sameDate(exam.date, date)) {
          continue;
        }

        final overlaps =
            start < exam.end &&
            end > exam.start;

        if (!overlaps) continue;

        if (exam.room == room) {
          return '$room is occupied by ${exam.block} '
              'from ${_time(exam.start)} '
              'to ${_time(exam.end)}. '
              'Select another room or time. '
              'Your other entries are preserved.';
        }

        if (exam.block == block) {
          return '$block already has an examination '
              'during this time.';
        }

        if (proctor != 'Not assigned' &&
            exam.proctor == proctor) {
          return '$proctor already has an assigned '
              'examination during this time.';
        }
      }

      return null;
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, update) {
            void change(VoidCallback action) {
              update(() {
                action();
                error = checkConflict();
              });
            }

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(18),
              ),
              child: SizedBox(
                width: 696,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        original == null
                            ? 'Add Examination Schedule'
                            : 'Edit Examination Schedule',
                        style: _style(
                          23,
                          weight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 24),

                      _dropdown<String>(
                        'Subject',
                        subject,
                        subjects,
                        (value) {
                          change(() => subject = value);
                        },
                      ),

                      _twoFields(
                        _dropdown<String>(
                          'Program',
                          program,
                          [csProgram, itProgram],
                          (value) {
                            change(() {
                              program = value;
                              block = _blocks(program).first;
                            });
                          },
                        ),

                        _dropdown<String>(
                          'Block',
                          block,
                          {
                            ..._blocks(program),
                            block,
                          }.toList(),
                          (value) {
                            change(() => block = value);
                          },
                        ),
                      ),

                      _twoFields(
                        _field(
                          'Date',
                          InkWell(
                            onTap: () async {
                              final selected =
                                  await showDatePicker(
                                context: dialogContext,
                                initialDate: date,
                                firstDate: DateTime(2025),
                                lastDate: DateTime(
                                  2035, 12, 31,
                                ),
                              );

                              if (selected != null &&
                                  dialogContext.mounted) {
                                change(() {
                                  date = selected;
                                });
                              }
                            },
                            child: InputDecorator(
                              decoration: _decoration(),
                              child: Text(
                                _fullDate(date),
                                style: _style(13),
                              ),
                            ),
                          ),
                        ),

                        _dropdown<String>(
                          'Room',
                          room,
                          rooms,
                          (value) {
                            change(() => room = value);
                          },
                          invalid: error != null,
                        ),
                      ),

                      _twoFields(
                        _field(
                          'Start time',
                          InkWell(
                            onTap: () async {
                              final selected =
    await AdminSelectors.selectTime(
  dialogContext,
  selected: start,
);

if (selected != null &&
    dialogContext.mounted) {
  change(() {
    start = selected;
  });
}
                            },
                            child: InputDecorator(
                              decoration: _decoration(
                                invalid: error != null,
                              ),
                              child: Text(
                                _time(start),
                                style: _style(13),
                              ),
                            ),
                          ),
                        ),

                        _field(
                          'End time',
                          InkWell(
                            onTap: () async {
                              final selected =
    await AdminSelectors.selectTime(
  dialogContext,
  selected: end,
);

if (selected != null &&
    dialogContext.mounted) {
  change(() {
    end = selected;
  });
}
                            },
                            child: InputDecorator(
                              decoration: _decoration(
                                invalid: error != null,
                              ),
                              child: Text(
                                _time(end),
                                style: _style(13),
                              ),
                            ),
                          ),
                        ),
                      ),

                      _dropdown<String>(
                        'Proctor',
                        proctor,
                        proctors,
                        (value) {
                          change(() => proctor = value);
                        },
                      ),

                      Container(
                        width: double.infinity,
                        padding:
                            const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: error == null
                              ? const Color(0xFFEAF6FC)
                              : const Color(0xFFFBDDD9),
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                        child: Text(
                          error ??
                              'The system checks room and '
                              'proctor availability before '
                              'saving. Review the selected '
                              'date and examination times.',
                          style: _style(
                            12,
                            color:
                                error == null ? dark : red,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.end,
                        children: [
                          _button(
                            'Cancel',
                            () => Navigator.pop(
                              dialogContext,
                            ),
                            filled: false,
                          ),

                          const SizedBox(width: 12),

                          _button(
                            'Save Exam',
                            error != null
                                ? null
                                : () {
                                    final conflict =
                                        checkConflict();

                                    if (conflict != null) {
                                      update(() {
                                        error = conflict;
                                      });
                                      return;
                                    }

                                    setState(() {
                                      if (original == null) {
                                        _exams.add(
                                          AdminExam(
                                            subject,
                                            block,
                                            date,
                                            room,
                                            proctor,
                                            start,
                                            end,
                                          ),
                                        );
                                      } else {
                                        original.subject =
                                            subject;
                                        original.block =
                                            block;
                                        original.date =
                                            date;
                                        original.room =
                                            room;
                                        original.proctor =
                                            proctor;
                                        original.start =
                                            start;
                                        original.end = end;
                                      }

                                      _week = date.subtract(
                                        Duration(
                                          days:
                                              date.weekday - 1,
                                        ),
                                      );

                                      _filter =
                                          'All Programs';
                                      _missingOnly = false;
                                    });

                                    Navigator.pop(
                                      dialogContext,
                                    );

                                    _message(
                                      'Examination schedule '
                                      'saved. (Demo)',
                                    );
                                  },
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
      },
    );
  }

  // HAMBURGER MENU
  Widget _menu() {
    return Container(
      width: 400,
      color: const Color(0xFF4385A0),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              children: [
                for (final item in [
                  'Home',
                  'College',
                  'Examination',
                  'Approvals',
                  'Reports',
                  'Profile',
                ])
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: 8,
                    ),
                    child: Material(
                      color: item == 'Examination'
                          ? const Color(0xFF92BBCD)
                          : Colors.transparent,
                      borderRadius:
                          BorderRadius.circular(40),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 8,
                        ),
                        title: Text(
                          item,
                          style: _style(
                            24,
                            color: item == 'Examination'
                                ? dark
                                : Colors.white,
                            weight: FontWeight.w700,
                          ),
                        ),
                        trailing: item == 'Approvals'
                            ? _badge(
  '${AdminApprovalsScreen.pendingCount}',
  warning: true,
)
                            : null,
                        onTap: () {
                          setState(() {
                            _menuOpen = false;
                          });

                          if (item == 'Home') {
                            Navigator.pop(context);
                          } else if (
                            item != 'Examination'
                          ) {
                            Navigator.pop(context, item);
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Text(
            'Ms. ${AdminAccount.name}',
            style: _style(
              15,
              color: Colors.white,
              weight: FontWeight.w700,
            ),
          ),

          Text(
            'Administrator · ${AdminAccount.email}',
            style: _style(
              13,
              color: Colors.white,
            ),
          ),

          TextButton(
            onPressed: () =>
                Navigator.pop(context, 'Sign out'),
            child: Text(
              'Sign out',
              style: _style(
                13,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // EXAMINATION CONTENT
  Widget _content() {
    final exams = _filteredExams;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        44, 20, 44, 30,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '← Home',
              style: _style(
                13,
                color: accent,
              ),
            ),
          ),

          Row(
            children: [
              Expanded(
                child: Text(
                  exams.isEmpty
                      ? 'Exam Schedule'
                      : 'Examination\nSchedule',
                  style: _style(
                    exams.isEmpty ? 56 : 44,
                    color: header,
                    weight: FontWeight.w700,
                  ).copyWith(height: 1.05),
                ),
              ),

              _button(
                'Add Examination Schedule',
                () => _showExamForm(),
              ),
            ],
          ),

          const SizedBox(height: 18),

          _filters(),

          const SizedBox(height: 14),

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 75,
                child: Column(
                  children: [
                    if (exams.isEmpty) ...[
                      if (_filter != 'All Programs' ||
                          _missingOnly) ...[
                        _examTable([]),
                        const SizedBox(height: 14),
                      ],
                      _emptyState(),
                    ] else ...[
                      _examTable(exams),

                      const SizedBox(height: 10),

                      Align(
                        alignment:
                            Alignment.centerLeft,
                        child: Text(
                          'Examination dates and '
                          'assigned proctors',
                          style: _style(
                            12,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 20),

              Expanded(
                flex: 25,
                child: _summarySection(exams),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEAF6FC),
              Color(0xFFA5D5E1),
            ],
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 88,
              color: header,
              padding: const EdgeInsets.symmetric(
                horizontal: 44,
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/roam_logo_white_header.png',
                    width: 145,
                    height: 48,
                    fit: BoxFit.contain,
                  ),

                  const Spacer(),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        _menuOpen = !_menuOpen;
                      });
                    },
                    icon: const Icon(
                      Icons.menu,
                      size: 32,
                      color: Color(0xFFD9E9F0),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          scrollDirection:
                              Axis.horizontal,
                          child: SizedBox(
                            width:
                                constraints.maxWidth < 1250
                                    ? 1250
                                    : constraints.maxWidth,
                            child: _content(),
                          ),
                        );
                      },
                    ),
                  ),

                  if (_menuOpen)
                    Positioned.fill(
                      child: GestureDetector(
                        behavior:
                            HitTestBehavior.opaque,
                        onTap: () {
                          setState(() {
                            _menuOpen = false;
                          });
                        },
                        child: const SizedBox.expand(),
                      ),
                    ),

                  if (_menuOpen)
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: 0,
                      child: _menu(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// DASHED BORDER FOR EMPTY STATES
class _ExamDashedBorder extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF488AA9)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            1,
            1,
            size.width - 2,
            size.height - 2,
          ),
          const Radius.circular(20),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        final end =
            distance + 6 < metric.length
                ? distance + 6
                : metric.length;

        canvas.drawPath(
          metric.extractPath(distance, end),
          paint,
        );

        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(
    covariant CustomPainter oldDelegate,
  ) => false;
}
