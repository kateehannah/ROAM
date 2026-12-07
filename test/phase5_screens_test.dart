import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roam/main.dart';
import 'package:roam/screens/faculty_home_screen.dart';
import 'package:roam/screens/faculty_rooms_screen.dart';
import 'package:roam/screens/faculty_schedule_screen.dart';
import 'package:roam/screens/home_screen.dart';
import 'package:roam/screens/schedule_screen.dart';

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

  testWidgets('RoamApp renders AdminSignInScreen on desktop width', (tester) async {
    _setViewport(tester, const Size(1280, 800));

    await tester.pumpWidget(const RoamApp());
    await tester.pump();

    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Institutional email'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Student HomeScreen and ScheduleScreen render and toggle views', (tester) async {
    _setViewport(tester, const Size(390, 844));

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    expect(find.text('YOUR NEXT CLASSES'), findsOneWidget);
    expect(find.text('EXPLORE ROAM'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: ScheduleScreen()));
    await tester.pump();

    expect(find.text('Class'), findsOneWidget);
    expect(find.text('Schedule'), findsWidgets);

    await tester.tap(find.text('Day'));
    await tester.pump();
    expect(find.text('Mon'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FacultyHomeScreen and FacultyScheduleScreen render cleanly', (tester) async {
    _setViewport(tester, const Size(390, 844));

    await tester.pumpWidget(const MaterialApp(home: FacultyHomeScreen()));
    await tester.pump();

    expect(find.text('Faculty'), findsOneWidget);
    expect(find.text('YOUR NEXT CLASSES'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: FacultyScheduleScreen()));
    await tester.pump();

    expect(find.text('Class'), findsOneWidget);
    expect(find.text('Schedule'), findsWidgets);

    await tester.tap(find.text('Day'));
    await tester.pump();
    expect(find.text('Mon'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FacultyRoomsScreen renders RoomHub, floor pills, and My bookings', (tester) async {
    _setViewport(tester, const Size(390, 844));

    await tester.pumpWidget(const MaterialApp(home: FacultyRoomsScreen()));
    await tester.pump();

    expect(find.text('Room'), findsOneWidget);
    expect(find.text('Availability'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('1F'), findsOneWidget);
    expect(find.text('My bookings'), findsOneWidget);

    await tester.ensureVisible(find.text('My bookings'));
    await tester.tap(find.text('My bookings'));
    await tester.pump();
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('No bookings yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    expect(find.text('Availability'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
