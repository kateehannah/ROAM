import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roam/models/user_profile.dart';
import 'package:roam/screens/verify_account_screen.dart';
import 'package:roam/services/auth_service.dart';
import 'package:roam/services/supabase_config.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  group('UserProfile', () {
    test('fromJson parses all fields and defaults', () {
      final profile = UserProfile.fromJson({
        'id': 'user-123',
        'full_name': 'Yela Cueto',
        'school_id': '2023-01245',
        'email': 'yela@cics.edu.ph',
        'role': 'student',
        'program': 'BS Computer Science',
        'block': 'CS 3103',
        'contact': '09171234567',
        'office': null,
      });

      expect(profile.id, 'user-123');
      expect(profile.fullName, 'Yela Cueto');
      expect(profile.schoolId, '2023-01245');
      expect(profile.email, 'yela@cics.edu.ph');
      expect(profile.role, 'student');
      expect(profile.program, 'BS Computer Science');
      expect(profile.block, 'CS 3103');
      expect(profile.contact, '09171234567');
      expect(profile.office, isNull);

      final emptyDefaults = UserProfile.fromJson({});
      expect(emptyDefaults.id, '');
      expect(emptyDefaults.fullName, '');
      expect(emptyDefaults.email, '');
      expect(emptyDefaults.role, 'student');
    });

<<<<<<< HEAD
    test('toUpdateJson only sends self-editable fields and trims values', () {
=======
    test('toUpdateJson omits id and role and trims values', () {
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      const profile = UserProfile(
        id: 'user-123',
        fullName: '  Yela Cueto  ',
        schoolId: '2023-01245',
        email: 'yela@cics.edu.ph',
        role: 'admin',
        program: ' BS Computer Science ',
        block: '   ',
        contact: '09171234567',
        office: ' CICS Building ',
      );

      final updateMap = profile.toUpdateJson();

      expect(updateMap.containsKey('id'), isFalse);
      expect(updateMap.containsKey('role'), isFalse);
      expect(updateMap['full_name'], 'Yela Cueto');
<<<<<<< HEAD
      // Program / block / year level / SR-code are admin-assigned (never sent).
      expect(updateMap.containsKey('program'), isFalse);
      expect(updateMap.containsKey('block'), isFalse);
      expect(updateMap.containsKey('year_level'), isFalse);
      expect(updateMap.containsKey('school_id'), isFalse);
      expect(updateMap['avatar_url'], isNull);
=======
      expect(updateMap['program'], 'BS Computer Science');
      expect(updateMap['block'], isNull);
>>>>>>> b24862aa631c95905f89f309a399e70c2a47aa5c
      expect(updateMap['contact'], '09171234567');
      expect(updateMap['office'], 'CICS Building');
    });

    test('initials and roleLabel handle student, faculty, and admin', () {
      const student = UserProfile(
        id: '1',
        fullName: 'Yela Cueto',
        email: 's@cics.edu.ph',
        role: 'student',
      );
      const faculty = UserProfile(
        id: '2',
        fullName: 'John Glenn Manalo',
        email: 'f@cics.edu.ph',
        role: 'faculty',
      );
      const admin = UserProfile(
        id: '3',
        fullName: 'Lannie',
        email: 'a@cics.edu.ph',
        role: 'admin',
      );
      const blank = UserProfile(
        id: '4',
        fullName: '   ',
        email: 'b@cics.edu.ph',
        role: 'student',
      );

      expect(student.initials, 'YC');
      expect(student.roleLabel, 'Student');
      expect(faculty.initials, 'JM');
      expect(faculty.roleLabel, 'Faculty');
      expect(admin.initials, 'L');
      expect(admin.roleLabel, 'Admin');
      expect(blank.initials, '?');
    });
  });

  group('SupabaseConfig & AuthService safe defaults', () {
    test('isConfigured is false by default and currentUser is null', () {
      expect(SupabaseConfig.isConfigured, isFalse);
      expect(SupabaseConfig.isInitialized, isFalse);
      expect(AuthService.instance.currentUser, isNull);
    });
  });

  group('VerifyAccountScreen OTP handling', () {
    testWidgets('distributes pasted 6-digit OTP, validates incomplete input, and supports immediate resend', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: VerifyAccountScreen(
            email: 'student@cics.edu.ph',
            startCooldown: false,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Resend code'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Verify'));
      await tester.pump();
      expect(
        find.text('Please enter the complete 6-digit code.'),
        findsOneWidget,
      );

      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(6));

      await tester.enterText(fields.first, '123456');
      await tester.pump();

      for (var i = 0; i < 6; i++) {
        final fieldWidget = tester.widget<TextField>(fields.at(i));
        expect(fieldWidget.controller?.text, '${i + 1}');
      }
      expect(tester.takeException(), isNull);
    });
  });
}

