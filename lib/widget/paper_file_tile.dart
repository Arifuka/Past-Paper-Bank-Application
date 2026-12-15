import 'dart:io';

import 'package:flutter/material.dart';
import 'package:campus_buddy_kict/services/paper_file_service.dart';

/// Shows an attached paper file: small thumbnail, file name and
/// "PDF · 1.2 MB". Used on the add/edit form and on the detail screen.
/// [trailing] sits on the right (e.g. a remove button),
/// [footer] sits under the name (e.g. a Preview button).
class PaperFileTile extends StatelessWidget {
  const PaperFileTile({
    super.key,
    required this.path,
    this.trailing,
    this.footer,
  });

  final String path;
  final Widget? trailing;
  final Widget? footer;

  static const _textColor = Color(0xFF172033);
  static const _mutedTextColor = Color(0xFF657A99);

  @override
  Widget build(BuildContext context) {
    final size = fileSizeOf(path);
    final meta = size == null
        ? fileTypeOf(path)
        : '${fileTypeOf(path)} · ${formatBytes(size)}';

    return Row(
      children: [
        _Thumbnail(path: path),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fileNameOf(path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                meta,
                style: const TextStyle(color: _mutedTextColor, fontSize: 12),
              ),
              if (footer != null) ...[const SizedBox(height: 6), footer!],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Mini page with grey lines and a red PDF tag, or the photo itself.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final showImage = !isPdf(path) && fileSizeOf(path) != null;

    return Container(
      width: 52,
      height: 68,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: showImage
          ? Image.file(File(path), fit: BoxFit.cover)
          : Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (width, color) in const [
                        (40.0, Color(0xFF64748B)),
                        (32.0, Color(0xFFE2E8F0)),
                        (40.0, Color(0xFFE2E8F0)),
                        (36.0, Color(0xFFE2E8F0)),
                        (24.0, Color(0xFFE2E8F0)),
                      ]) ...[
                        Container(width: width, height: 3, color: color),
                        const SizedBox(height: 4),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  left: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      fileTypeOf(path),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
