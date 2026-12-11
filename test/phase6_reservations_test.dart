import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roam/models/user_profile.dart';
import 'package:roam/screens/faculty_rooms_screen.dart';
import 'package:roam/screens/home_screen.dart';
import 'package:roam/services/auth_service.dart';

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

  testWidgets('Student HomeScreen does NOT expose Rooms or My Requests (faculty only)', (tester) async {
    _setViewport(tester, const Size(390, 844));

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    expect(find.text('Rooms'), findsNothing);
    expect(find.text('My Requests'), findsNothing);
    expect(find.text('Schedule'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ReserveTrack status pills filter empty state cleanly', (tester) async {
    _setViewport(tester, const Size(390, 844));

    await tester.pumpWidget(
      const MaterialApp(home: FacultyRoomsScreen(initialPage: 'bookings')),
    );
    await tester.pump();

    expect(find.text('No bookings yet'), findsOneWidget);

    await tester.tap(find.text('Pending'));
    await tester.pump();
    expect(find.text('No pending requests'), findsOneWidget);

    await tester.tap(find.text('Approved'));
    await tester.pump();
    expect(find.text('No approved requests'), findsOneWidget);

    await tester.tap(find.text('Rejected'));
    await tester.pump();
    expect(find.text('No rejected requests'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pump();
    expect(find.text('No bookings yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Student opening FacultyRoomsScreen sees Access Restricted pop-up', (tester) async {
    _setViewport(tester, const Size(390, 844));
    AuthService.instance.cachedProfile = const UserProfile(
      id: 'student-test',
      fullName: 'Test Student',
      email: 'student@cics.edu.ph',
      role: 'student',
    );
    addTearDown(() {
      AuthService.instance.cachedProfile = null;
    });

    await tester.pumpWidget(
      const MaterialApp(home: FacultyRoomsScreen(initialPage: 'bookings')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Access Restricted'), findsOneWidget);
    expect(
      find.text('Room bookings and reservations are available to faculty members only.'),
      findsWidgets,
    );
    expect(find.text('Go Back'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
