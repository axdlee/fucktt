// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
// ignore_for_file: unnecessary_library_name
/// 图像工具模块
///
/// 提供图像尺寸获取、缓存键生成、尺寸限制等功能
library image_utils;

import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:crypto/crypto.dart';

/// 获取图像尺寸
///
/// 返回图像的宽度和高度
Size getImageSize(Uint8List image) {
  if (image.isEmpty) {
    throw ArgumentError(
        'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty');
  }

  img.Image? decoded = img.decodeImage(image);
  if (decoded == null) {
    throw ArgumentError(
        'IMAGE_PROCESSING_FAILED: Failed to decode image to get size');
  }

  return Size(width: decoded.width, height: decoded.height);
}

/// 生成缓存键
///
/// 基于图像数据哈希和处理参数生成唯一缓存键
String generateCacheKey(
  Uint8List imageData,
  int qualityLevel,
  int maxDimension,
  String compressionFormatName,
  List<String> pipelineSteps,
) {
  // 使用SHA-256哈希生成图像指纹
  final imageHash = sha256.convert(imageData).toString().substring(0, 16);

  // 组合处理参数生成完整的缓存键
  final params =
      '${qualityLevel}_${maxDimension}_${compressionFormatName}_${pipelineSteps.join('_')}';

  return 'img_${imageHash}_$params';
}

/// 强制执行最大尺寸限制
///
/// 如果图像超过maxDimension，自动缩放以节省内存
img.Image enforceMaxDimension(img.Image image, int maxDimension) {
  final width = image.width;
  final height = image.height;
  final maxDim = width > height ? width : height;

  // 如果未超过限制，直接返回
  if (maxDim <= maxDimension) {
    return image;
  }

  // 计算缩放比例
  final scale = maxDimension / maxDim;
  final newWidth = (width * scale).round();
  final newHeight = (height * scale).round();

  // 缩放图像
  return img.copyResize(
    image,
    width: newWidth,
    height: newHeight,
    interpolation: img.Interpolation.average, // 使用快速插值算法
  );
}

/// 图像尺寸类
class Size {
  final int width;
  final int height;

  Size({required this.width, required this.height});
}
