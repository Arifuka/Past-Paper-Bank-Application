// TEMPORARY preview only — do not commit.
// Run with: flutter run -t lib/preview_detail.dart
import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/data/papers.dart';
import 'package:campus_buddy_kict/screen/paper_detail_screen.dart';

void main() => runApp(const MaterialApp(home: _PreviewList()));

class _PreviewList extends StatelessWidget {
  const _PreviewList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preview: tap a paper')),
      body: ListView(
        children: [
          for (final paper in samplePapers)
            ListTile(
              title: Text('${paper.course} · ${paper.year}'),
              subtitle: Text('${paper.semester} · ${paper.paperType}'),
              onTap: () async {
                final result = await Navigator.push<PaperDetailResult>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaperDetailScreen(paper: paper),
                  ),
                );
                if (result == null || !context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      result.deleted
                          ? 'Deleted ${result.paper.course}'
                          : 'Back with ${result.paper.course}, '
                                'favourite: ${result.paper.isFavourite}',
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
