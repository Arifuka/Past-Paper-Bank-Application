import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_buddy_kict/main.dart';
import 'package:campus_buddy_kict/models/past_paper.dart';
import 'package:campus_buddy_kict/screen/about_screen.dart';
import 'package:campus_buddy_kict/services/paper_storage.dart';
import 'package:campus_buddy_kict/widget/empty_state.dart';

void main() {
  testWidgets('App opens on Papers and switches to About', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CampusBuddyKictApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Papers'), findsWidgets);
    expect(find.text('No papers found'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pump();
    expect(find.text('Version 1.0.0'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pump();
    expect(find.text('No papers found'), findsOneWidget);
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

  test('PaperStorage saves and loads the whole paper list', () async {
    SharedPreferences.setMockInitialValues({});
    const paper = PastPaper(
      'test-id',
      'CSCI 4311',
      2026,
      'Sem 1',
      'Final',
      'IIUM Library',
      hasAnswer: true,
      isFavourite: true,
    );
    final storage = PaperStorage();

    await storage.save([paper]);
    final loaded = await storage.load();

    expect(loaded, hasLength(1));
    expect(loaded.single.id, 'test-id');
    expect(loaded.single.course, 'CSCI 4311');
    expect(loaded.single.hasAnswer, isTrue);
    expect(loaded.single.isFavourite, isTrue);
  });
}
