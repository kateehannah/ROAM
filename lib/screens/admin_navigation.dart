
import 'package:flutter/material.dart';

import 'admin_college_screen.dart';
import 'admin_examination_screen.dart';
import 'admin_approvals_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_profile_screen.dart';

class AdminNavigation {
  static Future<void> open(
    BuildContext context,
    String feature,
  ) async {
    if (!context.mounted) return;

    Widget? destination;

    switch (feature) {
      case 'Home':
        Navigator.popUntil(
          context,
          (route) => route.isFirst,
        );
        return;

      case 'College':
        destination = const AdminCollegeScreen();
        break;

      case 'Rooms':
      case 'Manage rooms':
        destination = const AdminCollegeScreen(
          initialPage: 'rooms',
        );
        break;

      case 'Add block schedule':
        destination = const AdminCollegeScreen(
          initialPage: 'add',
        );
        break;

      case 'Wrong block':
        destination = const AdminCollegeScreen(
          initialPage: 'wrong',
        );
        break;

      case 'Block no schedule':
        destination = const AdminCollegeScreen(
          initialPage: 'missing',
        );
        break;

      case 'Examination':
        destination =
            const AdminExaminationScreen();
        break;

      case 'Add exam schedule':
        destination =
            const AdminExaminationScreen(
          initialPage: 'add',
        );
        break;

      case 'Exams no proctor':
        destination =
            const AdminExaminationScreen(
          initialPage: 'missing',
        );
        break;

      case 'Approvals':
      case 'Pending approvals':
      case 'Review approvals':
      case 'Room approval':
        destination =
            const AdminApprovalsScreen();
        break;

      case 'Reports':
        destination = const AdminReportsScreen();
        break;

      case 'Open reports':
      case 'Report details':
        destination = const AdminReportsScreen(
          initialFilter: 'Open',
        );
        break;

      case 'Projector report':
        destination = const AdminReportsScreen(
          initialFilter: 'projector',
        );
        break;

      case 'Lights report':
        destination = const AdminReportsScreen(
          initialFilter: 'lights',
        );
        break;

      case 'Profile':
        destination = const AdminProfileScreen();
        break;

      case 'Sign out':
      case 'Sign Out':
        await showAdminSignOutDialog(context);
        return;
    }

    final screen = destination;

    if (screen == null) return;

    final nextPage = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (context) => screen,
      ),
    );

    if (!context.mounted) return;

    if (nextPage != null) {
      await open(context, nextPage);
    }
  }
}
