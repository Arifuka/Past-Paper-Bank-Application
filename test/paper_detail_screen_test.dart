import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_buddy_kict/data/papers.dart';
import 'package:campus_buddy_kict/screen/paper_detail_screen.dart';
import 'package:campus_buddy_kict/widget/answer_badge.dart';

void main() {
  // samplePapers[0] = CSCD 2101, 2024, Sem 1, Final, KICT Library,
  // hasAnswer: true, isFavourite: true
  final paper = samplePapers[0];

  /// Opens the detail screen from a tiny host page (standing in for the
  /// list screen) and returns a getter for whatever the detail screen sent back.
  Future<PaperDetailResult? Function()> openDetail(WidgetTester tester) async {
    PaperDetailResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.push<PaperDetailResult>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaperDetailScreen(paper: paper),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => result;
  }

  testWidgets('AnswerBadge shows Answer or No answer', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AnswerBadge(hasAnswer: true),
              AnswerBadge(hasAnswer: false),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Answer'), findsOneWidget);
    expect(find.text('No answer'), findsOneWidget);
  });

  testWidgets('Detail screen shows every field and the badge', (tester) async {
    await openDetail(tester);

    expect(find.text('Paper details'), findsOneWidget);
    expect(find.text('CSCD 2101'), findsOneWidget);
    expect(find.byType(AnswerBadge), findsOneWidget);
    expect(find.text('2024'), findsOneWidget);
    expect(find.text('Sem 1'), findsOneWidget);
    expect(find.text('Final'), findsOneWidget);
    expect(find.text('KICT Library'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
  });

  testWidgets('Star toggles favourite and back returns the change', (
    tester,
  ) async {
    final result = await openDetail(tester);

    expect(find.byIcon(Icons.star), findsOneWidget);
    await tester.tap(find.byTooltip('Remove from favourites'));
    await tester.pump();
    expect(find.byIcon(Icons.star_border), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(result()!.deleted, isFalse);
    expect(result()!.paper.isFavourite, isFalse);
  });

  testWidgets('Cancel in the delete dialog keeps the paper', (tester) async {
    await openDetail(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this paper?'), findsOneWidget);
    expect(
      find.text(
        'CSCD 2101 (2024) will be removed from your list. '
        'This cannot be undone.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this paper?'), findsNothing);
    expect(find.text('Paper details'), findsOneWidget);
  });

  testWidgets('Confirming delete returns a deleted result', (tester) async {
    final result = await openDetail(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Paper details'), findsNothing);
    expect(result()!.deleted, isTrue);
    expect(result()!.paper.id, paper.id);
  });

  testWidgets('Edit opens the form and shows the saved change', (tester) async {
    // Tall test screen so the whole form, Save button included, fits.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final result = await openDetail(tester);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit paper'), findsOneWidget);

    // Third text field on Farah's form is "Kept at / contact".
    await tester.enterText(find.byType(TextFormField).at(2), 'IIUM Library');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Paper details'), findsOneWidget);
    expect(find.text('IIUM Library'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(result()!.paper.location, 'IIUM Library');
    // Editing must not drop the favourite flag.
    expect(result()!.paper.isFavourite, isTrue);
  });
}
