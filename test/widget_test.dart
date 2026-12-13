import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_buddy_kict/main.dart';
import 'package:campus_buddy_kict/screen/about_screen.dart';
import 'package:campus_buddy_kict/widget/empty_state.dart';

void main() {
  testWidgets('App opens on Papers and switches to About', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CampusBuddyKictApp());

    expect(find.text('No papers found'), findsOneWidget);
    expect(find.text('Try changing your search or filters.'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('No papers yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();
    expect(find.text('Version 1.0.0'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(find.text('No papers yet'), findsOneWidget);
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

  testWidgets('Empty state shows its title and message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(
            title: 'No papers yet',
            message: 'Add a past paper to get started.',
          ),
        ),
      ),
    );

    expect(find.text('No papers yet'), findsOneWidget);
    expect(find.text('Add a past paper to get started.'), findsOneWidget);
  });
}
