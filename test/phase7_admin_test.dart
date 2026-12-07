import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roam/screens/admin_approvals_screen.dart';
import 'package:roam/screens/admin_college_screen.dart';
import 'package:roam/screens/admin_home_screen.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'AdminApprovalsScreen switches tabs cleanly with no auto-booked mock data',
    (tester) async {
      _setViewport(tester, const Size(1400, 900));

      await tester.pumpWidget(const MaterialApp(home: AdminApprovalsScreen()));
      await tester.pump();

      expect(find.text('Room Approvals'), findsWidgets);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Records'), findsOneWidget);
      expect(find.textContaining('Auto-booked'), findsNothing);
      expect(find.text('System'), findsNothing);
      expect(find.text('Automatic'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Records'));
      await tester.pump();

      expect(find.text('Decided By'), findsOneWidget);
      expect(
        find.text('0 historical records · All decisions require administrator approval'),
        findsOneWidget,
      );
      expect(find.textContaining('Automatic'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('AdminHomeScreen renders quick actions and dashboard panels', (tester) async {
    _setViewport(tester, const Size(1400, 900));

    await tester.pumpWidget(const MaterialApp(home: AdminHomeScreen()));
    await tester.pump();

    expect(find.text('Manage rooms'), findsOneWidget);
    expect(find.text('Review approvals'), findsOneWidget);
    expect(find.text('No pending room approvals'), findsOneWidget);
    expect(find.text('No recent decisions yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AdminCollegeScreen rooms view validates Add Room dialog', (tester) async {
    _setViewport(tester, const Size(1400, 900));

    await tester.pumpWidget(
      const MaterialApp(home: AdminCollegeScreen(initialPage: 'rooms')),
    );
    await tester.pump();

    expect(find.text('Manage Rooms'), findsWidgets);
    expect(find.text('Add Room'), findsOneWidget);

    await tester.tap(find.text('Add Room'));
    await tester.pumpAndSettle();

    expect(find.text('Save Room'), findsOneWidget);
    await tester.tap(find.text('Save Room'));
    await tester.pump();

    expect(find.text('Room code is required.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('AdminCollegeScreen block view opens Add Class Schedule dialog', (tester) async {
    _setViewport(tester, const Size(1400, 900));

    await tester.pumpWidget(
      const MaterialApp(home: AdminCollegeScreen(initialPage: 'block')),
    );
    await tester.pump();

    expect(find.text('No class schedule yet'), findsOneWidget);
    await tester.tap(find.text('Add class schedule'));
    await tester.pumpAndSettle();

    expect(find.text('Add Class Schedule'), findsOneWidget);
    expect(find.text('Save Schedule'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
