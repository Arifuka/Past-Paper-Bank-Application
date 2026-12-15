import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_buddy_kict/data/papers.dart';
import 'package:campus_buddy_kict/screen/paper_detail_screen.dart';
import 'package:campus_buddy_kict/services/paper_file_service.dart';

// A path that is not on the test machine: the app must cope with that
// (for example a paper saved on another phone).
const _path = '/no/such/folder/CSCD2101_Final_2024.pdf';

void main() {
  final withFile = samplePapers[0].copyWith(filePath: _path);

  test('file helpers', () {
    expect(fileNameOf(_path), 'CSCD2101_Final_2024.pdf');
    expect(fileTypeOf(_path), 'PDF');
    expect(isPdf(_path), isTrue);
    expect(formatBytes(1258291), '1.2 MB');
    expect(formatBytes(35000), '35 KB');
  });

  group('Detail screen paper file', () {
    testWidgets('says so when there is no file', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: PaperDetailScreen(paper: samplePapers[0])),
      );
      expect(find.text('Paper file'), findsOneWidget);
      expect(
        find.text('No file uploaded yet. Tap Edit to add one.'),
        findsOneWidget,
      );
      expect(find.text('Preview'), findsNothing);
    });

    testWidgets('shows the file with Preview and Download', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: PaperDetailScreen(paper: withFile)),
      );
      expect(find.text('CSCD2101_Final_2024.pdf'), findsOneWidget);
      expect(find.text('Preview'), findsOneWidget);
      expect(find.text('Download'), findsOneWidget);
    });

    testWidgets('Preview opens the preview screen', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(home: PaperDetailScreen(paper: withFile)),
      );
      await tester.tap(find.text('Preview'));
      await tester.pumpAndSettle();

      expect(find.text('Preview paper'), findsOneWidget);
      expect(find.text('File not found on this phone.'), findsOneWidget);
      expect(find.text('Download paper'), findsOneWidget);
    });
  });
}
