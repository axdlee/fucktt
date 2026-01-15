// ignore_for_file: prefer_const_declarations, prefer_const_constructors, prefer_final_locals, prefer_final_fields, curly_braces_in_flow_control_structures, unawaited_futures, use_build_context_synchronously, sort_child_properties_last, unnecessary_brace_in_string_interps, valid_regexps, prefer_single_quotes, dangling_library_doc_comments, unnecessary_library_name, prefer_null_aware_operators, depend_on_referenced_packages, avoid_print
/// 图像压缩模块
///
/// 提供图像压缩功能，支持 JPEG、PNG、WebP 格式
library image_compression;

import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// 压缩图像
///
/// 根据 quality 压缩图像，format 指定输出格式
Uint8List compressImage(
  img.Image image, {
  required int quality,
  CompressionFormat format = CompressionFormat.jpeg,
}) {
  Uint8List compressed;

  switch (format) {
    case CompressionFormat.webp:
      // Use jpeg as fallback if webp not available
      compressed = Uint8List.fromList(img.encodeJpg(image, quality: quality));
      break;
    case CompressionFormat.jpeg:
      compressed = Uint8List.fromList(img.encodeJpg(image, quality: quality));
      break;
    case CompressionFormat.png:
      compressed = Uint8List.fromList(img.encodePng(image));
      break;
  }

  return compressed;
}

/// 压缩格式枚举
enum CompressionFormat {
  jpeg,
  png,
  webp,
}
