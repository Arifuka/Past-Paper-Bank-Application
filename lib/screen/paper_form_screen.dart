import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/models/past_paper.dart';

class PaperFormScreen extends StatefulWidget {
  const PaperFormScreen({super.key, this.paper});

  final PastPaper? paper;

  @override
  State<PaperFormScreen> createState() => _PaperFormScreenState();
}

class _PaperFormScreenState extends State<PaperFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _courseCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _semester = 'Sem 1';
  String _paperType = 'Final';
  bool _hasAnswer = false;

  static const _semesters = ['Sem 1', 'Sem 2', 'Sem 3'];
  static const _paperTypes = ['Final', 'Mid-term', 'Quiz'];

  @override
  void initState() {
    super.initState();
    final p = widget.paper;
    if (p != null) {
      _courseCtrl.text = p.course;
      _yearCtrl.text = '${p.year}';
      _locationCtrl.text = p.location;
      _semester = p.semester;
      _paperType = p.paperType;
      _hasAnswer = p.hasAnswer;
    }
  }

  @override
  void dispose() {
    _courseCtrl.dispose();
    _yearCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final course = _courseCtrl.text.trim().toUpperCase();
    final year = int.parse(_yearCtrl.text.trim());
    final location = _locationCtrl.text.trim();

    final paper = widget.paper == null
        ? PastPaper(
            DateTime.now().millisecondsSinceEpoch.toString(),
            course,
            year,
            _semester,
            _paperType,
            location,
            hasAnswer: _hasAnswer,
          )
        : widget.paper!.copyWith(
            course: course,
            year: year,
            semester: _semester,
            paperType: _paperType,
            location: location,
            hasAnswer: _hasAnswer,
          );
    Navigator.pop(context, paper);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D7D75),
        foregroundColor: Colors.white,
        title: Text(widget.paper == null ? 'Add paper' : 'Edit paper'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Course code'),
            const SizedBox(height: 8),

            TextFormField(
              controller: _courseCtrl,
              decoration: const InputDecoration(
                helperText: 'Format: 4 letters + 4 digits, e.g. CSCI 4311',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'Course code is required';
                if (!RegExp(r'^[A-Z]{4}\s?\d{4}$').hasMatch(t)) {
                  return 'Format: 4 letters + 4 digits, e.g. CSCI 4311';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text('Year'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _yearCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final year = int.tryParse(v?.trim() ?? '');
                if (year == null || year < 2000 || year > 2026) {
                  return 'Enter a valid 4-digit year, e.g. 2026';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            const Text('Semester'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _semester,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              items: _semesters
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _semester = v!),
            ),
            const SizedBox(height: 16),
            const Text('Paper type'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _paperType,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              items: _paperTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) => setState(() => _paperType = v!),
            ),
            const SizedBox(height: 16),
            const Text('Kept at / contact'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v?.trim().isEmpty ?? true)
                  ? 'Kept at / contact is required'
                  : null,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Has answer'),
              value: _hasAnswer,
              onChanged: (v) => setState(() => _hasAnswer = v),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0D7D75),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
