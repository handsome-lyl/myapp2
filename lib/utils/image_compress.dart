import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// 图片压缩参数：最长边超过 [maxImageSide] 时等比缩小，统一转 JPEG。
const int maxImageSide = 1280;
const int imageJpegQuality = 80;

/// 压缩图片字节，失败时返回原数据
Uint8List compressImage(Uint8List bytes) {
  final img.Image? decoded = img.decodeImage(bytes);
  if (decoded == null) return bytes;

  img.Image result = decoded;
  if (result.width > maxImageSide || result.height > maxImageSide) {
    final bool widthIsLonger = result.width >= result.height;
    result = img.copyResize(
      result,
      width: widthIsLonger ? maxImageSide : null,
      height: widthIsLonger ? null : maxImageSide,
      interpolation: img.Interpolation.linear,
    );
  }
  return Uint8List.fromList(img.encodeJpg(result, quality: imageJpegQuality));
}
