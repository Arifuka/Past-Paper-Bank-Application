import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:campus_buddy_kict/services/paper_file_service.dart';

/// What the preview sends back to the add/edit form.
enum PreviewAction { replace }

/// Shows a paper file full screen: PDF page by page, or a photo you can zoom.
///
/// [fromForm] true  -> opened from the add/edit form: "Replace file" + "Done".
/// [fromForm] false -> opened from the detail screen: "Download paper".
class PaperPreviewScreen extends StatefulWidget {
  const PaperPreviewScreen({
    super.key,
    required this.path,
    this.fromForm = false,
  });

  final String path;
  final bool fromForm;

  @override
  State<PaperPreviewScreen> createState() => _PaperPreviewScreenState();
}

class _PaperPreviewScreenState extends State<PaperPreviewScreen> {
  static const _teal = Color(0xFF0D7D75);
  static const _textColor = Color(0xFF172033);
  static const _mutedTextColor = Color(0xFF657A99);

  PdfController? _pdfController;
  late final bool _fileExists;

  @override
  void initState() {
    super.initState();
    _fileExists = fileSizeOf(widget.path) != null;
    if (_fileExists && isPdf(widget.path)) {
      _pdfController = PdfController(
        document: PdfDocument.openFile(widget.path),
      );
    }
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = fileSizeOf(widget.path);

    return Scaffold(
      backgroundColor: const Color(0xFFE2E8F0),
      appBar: AppBar(
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        title: Text(widget.fromForm ? 'Preview file' : 'Preview paper'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildFileBar(size),
              const SizedBox(height: 12),
              Expanded(child: _buildViewer()),
              if (_pdfController != null) _buildPageControls(),
              const SizedBox(height: 12),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileBar(int? size) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.description_outlined, color: _teal, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              fileNameOf(widget.path),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _textColor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (size != null)
            Text(
              formatBytes(size),
              style: const TextStyle(color: _mutedTextColor, fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _buildViewer() {
    if (!_fileExists) {
      return const Center(
        child: Text(
          'File not found on this phone.',
          style: TextStyle(color: _mutedTextColor, fontSize: 14),
        ),
      );
    }

    final controller = _pdfController;
    final Widget viewer = controller != null
        ? PdfView(controller: controller)
        : InteractiveViewer(
            maxScale: 5,
            child: Image.file(File(widget.path), fit: BoxFit.contain),
          );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: viewer,
    );
  }

  Widget _buildPageControls() {
    final controller = _pdfController!;
    const duration = Duration(milliseconds: 250);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: PdfPageNumber(
        controller: controller,
        builder: (context, loadingState, page, pagesCount) {
          final total = pagesCount ?? 0;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filled(
                tooltip: 'Previous page',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _teal,
                  disabledBackgroundColor: Colors.white,
                ),
                onPressed: page > 1
                    ? () => controller.previousPage(
                        duration: duration,
                        curve: Curves.easeOut,
                      )
                    : null,
                icon: const Icon(Icons.chevron_left),
              ),
              const SizedBox(width: 16),
              Text(
                'Page $page of $total',
                style: const TextStyle(
                  color: _textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 16),
              IconButton.filled(
                tooltip: 'Next page',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _teal,
                  disabledBackgroundColor: Colors.white,
                ),
                onPressed: page < total
                    ? () => controller.nextPage(
                        duration: duration,
                        curve: Curves.easeIn,
                      )
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActions() {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const padding = EdgeInsets.symmetric(vertical: 14);
    const labelStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);

    if (!widget.fromForm) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _fileExists
              ? () => downloadPaperFile(context, widget.path)
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: _teal,
            padding: padding,
            shape: shape,
            textStyle: labelStyle,
          ),
          icon: const Icon(Icons.download),
          label: const Text('Download paper'),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context, PreviewAction.replace),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _teal,
              side: const BorderSide(color: _teal),
              padding: padding,
              shape: shape,
              textStyle: labelStyle,
            ),
            child: const Text('Replace file'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: _teal,
              padding: padding,
              shape: shape,
              textStyle: labelStyle,
            ),
            child: const Text('Done'),
          ),
        ),
      ],
    );
  }
}

/// Saves a copy of the paper file through the phone's "Save to" dialog and
/// shows a message. Used by the detail screen and the preview screen.
/// Returns true when the file was saved.
Future<bool> downloadPaperFile(
  BuildContext context,
  String path, {
  PaperFileService? service,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final saved = await (service ?? PaperFileService()).download(path);
    if (saved) {
      messenger.showSnackBar(const SnackBar(content: Text('Paper downloaded')));
    }
    return saved;
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not download the paper')),
    );
    return false;
  }
}
