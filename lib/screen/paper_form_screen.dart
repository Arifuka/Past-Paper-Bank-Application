import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/models/past_paper.dart';
import 'package:campus_buddy_kict/screen/paper_preview_screen.dart';
import 'package:campus_buddy_kict/services/paper_file_service.dart';
import 'package:campus_buddy_kict/widget/paper_file_tile.dart';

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
  // Paper file (upload + preview).
  final _fileService = PaperFileService();
  String? _filePath;
  bool _picking = false;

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
      _filePath = p.filePath;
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
            filePath: _filePath,
          )
        : widget.paper!.copyWith(
            course: course,
            year: year,
            semester: _semester,
            paperType: _paperType,
            location: location,
            hasAnswer: _hasAnswer,
            filePath: _filePath,
            removeFile: _filePath == null,
          );
    Navigator.pop(context, paper);
  }

  /// Opens the phone's file picker and keeps the chosen file.
  Future<void> _pickFile() async {
    setState(() => _picking = true);
    try {
      final path = await _fileService.pickAndKeep();
      if (path != null && mounted) setState(() => _filePath = path);
    } on PaperFileException catch (e) {
      _showMessage(e.message);
    } catch (_) {
      _showMessage('Could not open the file');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  /// Opens the file full screen. "Replace file" there picks a new one.
  Future<void> _previewFile() async {
    final path = _filePath;
    if (path == null) return;
    final action = await Navigator.push<PreviewAction>(
      context,
      MaterialPageRoute(
        builder: (_) => PaperPreviewScreen(path: path, fromForm: true),
      ),
    );
    if (action == PreviewAction.replace && mounted) await _pickFile();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Upload box when there is no file, file card when there is one.
  Widget _buildFileField() {
    const teal = Color(0xFF0D7D75);
    const muted = Color(0xFF657A99);
    final path = _filePath;

    if (path == null) {
      return Material(
        color: const Color(0xFFF0FDFA),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: teal, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _picking ? null : _pickFile,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFFCCFBF1),
                    child: _picking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload, color: teal, size: 20),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap to upload the paper',
                    style: TextStyle(
                      color: teal,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'PDF, JPG or PNG · max 10 MB',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: PaperFileTile(
        path: path,
        footer: TextButton.icon(
          onPressed: _previewFile,
          style: TextButton.styleFrom(
            backgroundColor: const Color(0xFFCCFBF1),
            foregroundColor: teal,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          icon: const Icon(Icons.visibility_outlined, size: 16),
          label: const Text('Preview'),
        ),
        trailing: IconButton(
          tooltip: 'Remove file',
          onPressed: () => setState(() => _filePath = null),
          style: IconButton.styleFrom(backgroundColor: const Color(0xFFF1F5F9)),
          icon: const Icon(Icons.close, size: 16, color: muted),
        ),
      ),
    );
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 16), // new
              const Text('Paper file'), // new
              const SizedBox(height: 8), // new
              _buildFileField(),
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
      ),
    );
  }
}
