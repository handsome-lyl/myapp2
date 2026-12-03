import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../utils/image_compress.dart';

/// 笔记图片服务：负责选图、压缩、保存、读取与删除。
///
/// IO 平台（Android/Windows）保存为应用文档目录下的 jpg 文件，返回文件路径；
/// Web 平台没有文件系统，返回 base64 data URI。
abstract class NoteImageService {
  /// 选图并压缩保存，返回图片引用；用户取消时返回 null。
  /// [fromAlbum] 为 true 时打开相册/图片选择器，否则打开文件选择器。
  Future<String?> pickAndSave(String noteId, {required bool fromAlbum});

  /// 读取图片字节用于展示
  Future<Uint8List?> loadBytes(String ref);

  /// 删除图片资源
  Future<void> delete(String ref);
}

/// 选图 + 压缩的公共实现
Future<Uint8List?> pickAndCompressImage({required bool fromAlbum}) async {
  final PlatformFile? file = await FilePicker.pickFile(
    dialogTitle: fromAlbum ? '从相册选择图片' : '选择图片文件',
    type: fromAlbum ? FileType.image : FileType.custom,
    allowedExtensions: fromAlbum
        ? null
        : <String>['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'],
  );
  if (file == null) return null;
  final Uint8List bytes = await file.readAsBytes();
  return compressImage(bytes);
}
