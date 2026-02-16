import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Saves the picked file to app documents and returns the file path.
Future<String> savePickedImageToFile(XFile xFile) async {
  final dir = await getApplicationDocumentsDirectory();
  final name = path.basename(xFile.path);
  final uniqueName = '${DateTime.now().millisecondsSinceEpoch}_$name';
  final savedPath = path.join(dir.path, uniqueName);
  await File(xFile.path).copy(savedPath);
  return savedPath;
}
