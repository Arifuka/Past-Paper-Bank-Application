import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/widget/empty_state.dart';

class PaperScreen extends StatefulWidget {
  const PaperScreen({super.key});

  @override
  State<PaperScreen> createState() => _PaperScreenState();
}

class _PaperScreenState extends State<PaperScreen> {
  bool _filtersCleared = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Papers')),
      body: EmptyState(
        title: _filtersCleared ? 'No papers yet' : 'No papers found',
        message: _filtersCleared
            ? 'Add a past paper to get started.'
            : 'Try changing your search or filters.',
        actionLabel: _filtersCleared ? null : 'Clear filters',
        onAction: _filtersCleared
            ? null
            : () {
                setState(() {
                  _filtersCleared = true;
                });
              },
      ),
    );
  }
}
