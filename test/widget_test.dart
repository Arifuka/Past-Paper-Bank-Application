import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_buddy_kict/main.dart';
import 'package:campus_buddy_kict/screen/about_screen.dart';

void main() {
  testWidgets('Profile screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusBuddyKictApp());

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Guest Student'), findsOneWidget);
  });

  testWidgets('About screen shows project and developer details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

    expect(find.text('PaperBank KICT'), findsOneWidget);
    expect(find.text('Version 1.0.0'), findsOneWidget);
    expect(find.text('Farhana Huda'), findsOneWidget);
    expect(
      find.text('2314096 · Navigation, storage, empty state'),
      findsOneWidget,
    );
  });
}
