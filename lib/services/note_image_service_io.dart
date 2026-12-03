import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'note_image_service_base.dart';

/// IO 平台实现：图片压缩后写入应用文档目录，笔记里只保存文件路径。
class IoNoteImageService implements NoteImageService {
  Future<Directory> _imageDirectory() async {
    final Directory documents = await getApplicationDocumentsDirectory();
    final Directory dir = Directory('${documents.path}/note_images');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<String?> pickAndSave(String noteId, {required bool fromAlbum}) async {
    final Uint8List? bytes = await pickAndCompressImage(fromAlbum: fromAlbum);
    if (bytes == null) return null;

    final Directory dir = await _imageDirectory();
    final String fileName =
        '${noteId}_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final File file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  @override
  Future<Uint8List?> loadBytes(String ref) async {
    final File file = File(ref);
    if (!await file.exists()) return null;
    return file.readAsBytes();
  }

  @override
  Future<void> delete(String ref) async {
    final File file = File(ref);
    if (await file.exists()) {
      await file.delete();
    }
  }
}

NoteImageService createNoteImageService() => IoNoteImageService();
