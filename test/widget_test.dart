import 'package:flutter_test/flutter_test.dart';
import 'package:roam/main.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('Register screen loads', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;

    await tester.pumpWidget(const RoamApp());

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Student ID'), findsOneWidget);
  });
}