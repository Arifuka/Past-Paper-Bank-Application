import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/widget/empty_state.dart';

class PaperScreen extends StatelessWidget {
  const PaperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Papers')),
      body: const EmptyState(
        title: 'No papers found',
        message: 'Try changing your search or filters.',
        actionLabel: 'Clear filters',
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: null,
        tooltip: 'Add paper',
        child: const Icon(Icons.add),
      ),
    );
  }
}
