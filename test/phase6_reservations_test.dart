import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roam/screens/faculty_rooms_screen.dart';
import 'package:roam/screens/home_screen.dart';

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

<<<<<<< HEAD
  testWidgets('Student HomeScreen does NOT expose Rooms or My Requests (faculty only)', (tester) async {
=======
  testWidgets('Student HomeScreen exposes Rooms and My Requests and opens them', (tester) async {
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
    _setViewport(tester, const Size(390, 844));

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

<<<<<<< HEAD
    expect(find.text('Rooms'), findsNothing);
    expect(find.text('My Requests'), findsNothing);
    expect(find.text('Schedule'), findsWidgets);
=======
    expect(find.text('Rooms'), findsOneWidget);
    expect(find.text('My Requests'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('My Requests'));
    await tester.tap(find.text('My Requests'));
    await tester.pumpAndSettle();

    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Approved'), findsOneWidget);
    expect(find.text('Rejected'), findsOneWidget);
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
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
}
