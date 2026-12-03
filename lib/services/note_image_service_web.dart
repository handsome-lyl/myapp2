import 'dart:convert';
import 'dart:typed_data';

import 'note_image_service_base.dart';

/// Web 实现：浏览器没有文件系统，图片压缩后以 base64 data URI 存入本地存储。
class WebNoteImageService implements NoteImageService {
  @override
  Future<String?> pickAndSave(String noteId, {required bool fromAlbum}) async {
    final Uint8List? bytes = await pickAndCompressImage(fromAlbum: fromAlbum);
    if (bytes == null) return null;
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  @override
  Future<Uint8List?> loadBytes(String ref) async {
    final int commaIndex = ref.indexOf(',');
    if (!ref.startsWith('data:') || commaIndex < 0) return null;
    try {
      return base64Decode(ref.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> delete(String ref) async {
    // base64 内联在笔记数据里，随笔记一起删除
  }
}

NoteImageService createNoteImageService() => WebNoteImageService();
