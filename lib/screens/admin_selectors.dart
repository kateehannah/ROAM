
import 'package:flutter/material.dart';
import 'admin_approvals_screen.dart';

class AdminSelectors {
  static Future<T?> _showSelector<T>(
    BuildContext context, {
    required String title,
    required List<T> options,
    required T selected,
    required String Function(T) display,
    bool timeSelector = false,
  }) {
    return showDialog<T>(
      context: context,
      barrierColor: const Color(0x55000000),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(
              color: Color(0xFF4385A0),
              width: 2,
            ),
          ),
          child: SizedBox(
            width: 288,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AdminDesktopUI.style(
                      timeSelector ? 18 : 20,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight:
                            timeSelector ? 290 : 320,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: options.length,
                        separatorBuilder: (_, _) =>
                            SizedBox(
                          height: timeSelector ? 2 : 8,
                        ),
                        itemBuilder: (context, index) {
                          final option = options[index];

                          if (timeSelector) {
                            return ListTile(
                              dense: true,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),
                              tileColor: option == selected
                                  ? const Color(0xFFE2EFF5)
                                  : Colors.white,
                              title: Text(
                                display(option),
                                style: AdminDesktopUI.style(
                                  14,
                                ),
                              ),
                              onTap: () => Navigator.pop(
                                dialogContext,
                                option,
                              ),
                            );
                          }

                          return SizedBox(
                            width: double.infinity,
                            child: AdminDesktopUI.button(
                              display(option),
                              () => Navigator.pop(
                                dialogContext,
                                option,
                              ),
                              filled: option == selected,
                            ),
                          );
                        },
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
  }

  // ROOM SELECTOR
  static Future<String?> selectRoom(
    BuildContext context, {
    required String selected,
    required List<String> rooms,
  }) {
    final options = {
      'CICS 401',
      'CICS 402',
      'LAB 2',
      ...rooms,
      selected,
    }.toList();

    return _showSelector<String>(
      context,
      title: 'Select room',
      options: options,
      selected: selected,
      display: (room) => room,
    );
  }

  // TIME FORMATTING
  static String formatTime(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    final displayHour =
        hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:'
        '${minute.toString().padLeft(2, '0')} '
        '${hour < 12 ? 'AM' : 'PM'}';
  }

  // SCHEDULE TIME SELECTOR
  static Future<int?> selectTime(
    BuildContext context, {
    required int selected,
  }) {
    return _showSelector<int>(
      context,
      title: 'Select time · until 7 PM',
      options: List.generate(
        23,
        (index) => 480 + index * 30,
      ),
      selected: selected,
      display: formatTime,
      timeSelector: true,
    );
  }

  // REUSABLE SELECTOR INPUT FIELD
  static Widget field({
    required String value,
    required VoidCallback onTap,
    bool invalid = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: InputDecorator(
        decoration:
            AdminDesktopUI.inputDecoration().copyWith(
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: invalid
                  ? AdminDesktopUI.red
                  : AdminDesktopUI.border,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value,
                style: AdminDesktopUI.style(14),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              color: AdminDesktopUI.muted,
            ),
          ],
        ),
      ),
    );
  }
}
