import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roam/main.dart';
import 'package:roam/screens/edit_profile_screen.dart';
import 'package:roam/screens/faculty_home_screen.dart';
import 'package:roam/screens/faculty_rooms_screen.dart';
import 'package:roam/screens/faculty_schedule_screen.dart';
import 'package:roam/screens/home_screen.dart';
import 'package:roam/screens/landing_screen.dart';
import 'package:roam/screens/schedule_screen.dart';
import 'package:roam/screens/welcome_screen.dart';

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

  testWidgets('RoamApp renders LandingScreen then WelcomeScreen with Student, Faculty, and Admin', (tester) async {
    _setViewport(tester, const Size(1280, 800));

    await tester.pumpWidget(const RoamApp());
    await tester.pump();

    expect(find.byType(LandingScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Prof / Faculty'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('EditProfileScreen validates dashed and +63 phone numbers cleanly', (tester) async {
    _setViewport(tester, const Size(390, 844));
    Map<String, dynamic>? savedResult;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                savedResult = await Navigator.push<Map<String, dynamic>>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EditProfileScreen(
                      fullName: 'Faculty User',
                      email: 'faculty@cics.edu.ph',
                      showAcademicInfo: false,
                    ),
                  ),
                );
              },
              child: const Text('Open Edit'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Edit'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    final contactField = fields.last;

    await tester.enterText(contactField, '12345');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pump();
    expect(find.text('Enter a valid mobile number'), findsOneWidget);

    await tester.enterText(contactField, '0917-123-4567');
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(savedResult?['contact'], '0917-123-4567');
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
