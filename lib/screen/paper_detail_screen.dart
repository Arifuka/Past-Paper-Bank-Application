import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/models/past_paper.dart';
import 'package:campus_buddy_kict/screen/paper_form_screen.dart';
import 'package:campus_buddy_kict/widget/answer_badge.dart';
import 'package:campus_buddy_kict/screen/paper_preview_screen.dart';
import 'package:campus_buddy_kict/widget/paper_file_tile.dart';

/// What the detail screen sends back to the list screen when it closes.
/// [paper] is the latest version (after edits or a favourite toggle).
/// [deleted] is true when the user confirmed Delete.
class PaperDetailResult {
  const PaperDetailResult(this.paper, {this.deleted = false});

  final PastPaper paper;
  final bool deleted;
}

class PaperDetailScreen extends StatefulWidget {
  const PaperDetailScreen({super.key, required this.paper});

  final PastPaper paper;

  @override
  State<PaperDetailScreen> createState() => _PaperDetailScreenState();
}

class _PaperDetailScreenState extends State<PaperDetailScreen> {
  static const _teal = Color(0xFF0D7D75);
  static const _pageBackground = Color(0xFFF3F6F7);
  static const _textColor = Color(0xFF172033);
  static const _mutedTextColor = Color(0xFF657A99);
  static const _dividerColor = Color(0xFFDCE4EF);
  static const _red = Color(0xFFDC2626);
  static const _star = Color(0xFFF59E0B);

  late PastPaper _paper;
  bool _downloaded = false;

  @override
  void initState() {
    super.initState();
    _paper = widget.paper;
  }

  void _toggleFavourite() {
    setState(() {
      _paper = _paper.copyWith(isFavourite: !_paper.isFavourite);
    });
  }

  Future<void> _edit() async {
    final edited = await Navigator.push<PastPaper>(
      context,
      MaterialPageRoute(builder: (_) => PaperFormScreen(paper: _paper)),
    );
    if (edited == null || !mounted) return;
    setState(() {
      if (edited.filePath != _paper.filePath) _downloaded = false;
      _paper = edited;
    });
  }

  void _preview(String path) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaperPreviewScreen(path: path)),
    );
  }

  Future<void> _download(String path) async {
    final saved = await downloadPaperFile(context, path);
    if (saved && mounted) setState(() => _downloaded = true);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(paper: _paper),
    );
    if (confirmed != true || !mounted) return;
    Navigator.pop(context, PaperDetailResult(_paper, deleted: true));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<PaperDetailResult>(
      canPop: false,
      // Back arrow or system back: always hand the latest paper to the list.
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(context, PaperDetailResult(_paper));
      },
      child: Scaffold(
        backgroundColor: _pageBackground,
        appBar: AppBar(
          backgroundColor: _teal,
          foregroundColor: Colors.white,
          title: const Text('Paper details'),
          actions: [
            IconButton(
              onPressed: _toggleFavourite,
              tooltip: _paper.isFavourite
                  ? 'Remove from favourites'
                  : 'Add to favourites',
              icon: Icon(
                _paper.isFavourite ? Icons.star : Icons.star_border,
                color: _paper.isFavourite ? _star : Colors.white,
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildDetailCard(),
            const SizedBox(height: 16),
            _buildFileCard(),
            const SizedBox(height: 16),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _paper.course,
            style: const TextStyle(
              color: _textColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          AnswerBadge(hasAnswer: _paper.hasAnswer),
          _buildRow('Year', '${_paper.year}'),
          _buildRow('Semester', _paper.semester),
          _buildRow('Paper type', _paper.paperType),
          _buildRow('Kept at / contact', _paper.location),
          _buildRow('Has answer', _paper.hasAnswer ? 'Yes' : 'No'),
        ],
      ),
    );
  }

    /// "Paper file" card: Preview + Download, or a note when there is no file.
  Widget _buildFileCard() {
    final path = _paper.filePath;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    const buttonPadding = EdgeInsets.symmetric(vertical: 12);
    const buttonText = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paper file',
            style: TextStyle(
              color: _textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (path == null)
            const Text(
              'No file uploaded yet. Tap Edit to add one.',
              style: TextStyle(color: _mutedTextColor, fontSize: 14),
            )
          else ...[
            PaperFileTile(path: path),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _preview(path),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFCCFBF1),
                      foregroundColor: _teal,
                      padding: buttonPadding,
                      shape: buttonShape,
                      textStyle: buttonText,
                    ),
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Preview'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _download(path),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _teal,
                      side: const BorderSide(color: _teal),
                      padding: buttonPadding,
                      shape: buttonShape,
                      textStyle: buttonText,
                    ),
                    icon: Icon(
                      _downloaded ? Icons.check : Icons.download,
                      size: 18,
                    ),
                    label: Text(_downloaded ? 'Downloaded' : 'Download'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Column(
      children: [
        const SizedBox(height: 14),
        const Divider(height: 1, thickness: 1, color: _dividerColor),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: _mutedTextColor, fontSize: 14),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: _textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActions() {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const padding = EdgeInsets.symmetric(vertical: 14);
    const labelStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);

    return Row(
      children: [
        Expanded(
          child: FilledButton(
            onPressed: _edit,
            style: FilledButton.styleFrom(
              backgroundColor: _teal,
              foregroundColor: Colors.white,
              padding: padding,
              shape: shape,
              textStyle: labelStyle,
            ),
            child: const Text('Edit'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: _confirmDelete,
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _red,
              side: const BorderSide(color: _red),
              padding: padding,
              shape: shape,
              textStyle: labelStyle,
            ),
            child: const Text('Delete'),
          ),
        ),
      ],
    );
  }
}

/// "Delete this paper?" dialog. Pops true for Delete, false for Cancel.
class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.paper});

  final PastPaper paper;

  static const _textColor = Color(0xFF172033);
  static const _mutedTextColor = Color(0xFF657A99);
  static const _borderColor = Color(0xFFDCE4EF);
  static const _red = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const padding = EdgeInsets.symmetric(vertical: 14);
    const labelStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Delete this paper?',
              style: TextStyle(
                color: _textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${paper.course} (${paper.year}) will be removed from your '
              'list. This cannot be undone.',
              style: const TextStyle(color: _mutedTextColor, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _textColor,
                      side: const BorderSide(color: _borderColor),
                      padding: padding,
                      shape: shape,
                      textStyle: labelStyle,
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: _red,
                      foregroundColor: Colors.white,
                      padding: padding,
                      shape: shape,
                      textStyle: labelStyle,
                    ),
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
