import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_buddy_kict/data/papers.dart';
import 'package:campus_buddy_kict/models/past_paper.dart';
import 'package:campus_buddy_kict/screen/paper_form_screen.dart';

// A path that is not on the test machine: the app must cope with that
// (for example a paper saved on another phone).
const _path = '/no/such/folder/CSCD2101_Final_2024.pdf';

void main() {
  final withFile = samplePapers[0].copyWith(filePath: _path);

  group('PastPaper filePath', () {
    test('is saved and loaded with the paper', () {
      final loaded = PastPaper.fromJson(withFile.toJson());
      expect(loaded.filePath, _path);
    });

    test('old saved papers without a file still load', () {
      final json = samplePapers[1].toJson()..remove('filePath');
      expect(PastPaper.fromJson(json).filePath, isNull);
    });

    test('copyWith keeps the file unless removeFile is true', () {
      expect(withFile.copyWith(year: 2025).filePath, _path);
      expect(withFile.copyWith(removeFile: true).filePath, isNull);
    });
  });

  group('Form paper file', () {
    testWidgets('new paper shows the upload box', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: PaperFormScreen()));
      expect(find.text('Paper file'), findsOneWidget);
      expect(find.text('Tap to upload the paper'), findsOneWidget);
      expect(find.text('PDF, JPG or PNG · max 10 MB'), findsOneWidget);
    });

    testWidgets('removing the file and saving clears it', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      PastPaper? saved;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                saved = await Navigator.push<PastPaper>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaperFormScreen(paper: withFile),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('CSCD2101_Final_2024.pdf'), findsOneWidget);
      await tester.tap(find.byTooltip('Remove file'));
      await tester.pump();
      expect(find.text('Tap to upload the paper'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(saved, isNotNull);
      expect(saved!.filePath, isNull);
      expect(saved!.isFavourite, isTrue);
    });

    testWidgets('form Preview shows Replace file and Done', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(home: PaperFormScreen(paper: withFile)),
      );
      await tester.tap(find.text('Preview'));
      await tester.pumpAndSettle();

      expect(find.text('Preview file'), findsOneWidget);
      expect(find.text('Replace file'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Edit paper'), findsOneWidget);
    });
  });
}
