import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Handles exporting PNG snapshots and JSON backups via native share sheet,
/// and picking JSON backup files for restore.
class ExportService {
  Future<void> sharePng({
    required Uint8List bytes,
    required String fileName,
    String? subject,
  }) async {
    final safeName = _sanitizeFileName(fileName);
    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(tempDir.path, '$safeName.png'));
    await file.writeAsBytes(bytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        subject: subject ?? safeName,
      ),
    );
  }

  Future<void> shareJson({
    required String jsonContent,
    required String fileName,
    String? subject,
  }) async {
    final safeName = _sanitizeFileName(fileName);
    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(tempDir.path, '$safeName.json'));
    await file.writeAsString(jsonContent, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: subject ?? '$safeName backup',
      ),
    );
  }

  Future<String?> pickJsonBackupContent() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Select RISI CHART JSON backup',
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (picked == null) return null;

    final path = picked.path;
    if (path != null && path.isNotEmpty) {
      return File(path).readAsString();
    }
    return null;
  }

  String _sanitizeFileName(String raw) {
    final cleaned = raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return cleaned.isEmpty ? 'risi_chart' : cleaned;
  }
}
