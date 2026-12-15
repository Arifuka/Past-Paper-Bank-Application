import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Thrown when the picked file cannot be used (for example it is too big).
class PaperFileException implements Exception {
  const PaperFileException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Picks, keeps and downloads the exam paper file of a [PastPaper].
///
/// The picked file is copied into the app's own documents folder, so it is
/// still there after the app restarts. Only its path is stored in the paper.
class PaperFileService {
  static const allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];
  static const maxBytes = 10 * 1024 * 1024; // 10 MB

  /// Opens the phone's file picker and copies the chosen file into the app.
  /// Returns the new path, or null if the user cancelled.
  Future<String?> pickAndKeep() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    if (picked == null) return null;

    final reportedSize = picked.lengthSync();
    if (reportedSize != null && reportedSize > maxBytes) {
      throw const PaperFileException('File is bigger than 10 MB');
    }
    final bytes = await picked.readAsBytes();
    if (bytes.length > maxBytes) {
      throw const PaperFileException('File is bigger than 10 MB');
    }

    // Each file gets its own folder, so the original file name is kept.
    final docs = await getApplicationDocumentsDirectory();
    final folder = Directory(
      '${docs.path}/papers/${DateTime.now().millisecondsSinceEpoch}',
    );
    await folder.create(recursive: true);
    final saved = File('${folder.path}/${picked.name}');
    await saved.writeAsBytes(bytes);
    return saved.path;
  }

  /// Opens the phone's "Save to" dialog so the user can keep a copy.
  /// Returns true when the file was saved.
  Future<bool> download(String path) async {
    final bytes = await File(path).readAsBytes();
    final savedTo = await FilePicker.saveFile(
      fileName: fileNameOf(path),
      bytes: bytes,
      mimeType: isPdf(path) ? 'application/pdf' : 'image/*',
    );
    return savedTo != null;
  }
}

/// "CSCD2101_Final_2024.pdf" from a full path.
String fileNameOf(String path) => path.split(RegExp(r'[\\/]')).last;

bool isPdf(String path) => path.toLowerCase().endsWith('.pdf');

/// "PDF", "JPG", "PNG"...
String fileTypeOf(String path) {
  final name = fileNameOf(path);
  final dot = name.lastIndexOf('.');
  return dot == -1 ? 'FILE' : name.substring(dot + 1).toUpperCase();
}

/// File size in bytes, or null when the file is not on this phone.
int? fileSizeOf(String path) {
  final file = File(path);
  return file.existsSync() ? file.lengthSync() : null;
}

/// 1258291 -> "1.2 MB", 35000 -> "34 KB".
String formatBytes(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / 1024).ceil()} KB';
}
