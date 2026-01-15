// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
// ignore_for_file: unnecessary_library_name
/// 图像操作模块
///
/// 提供各种图像预处理操作：裁剪、灰度化、直方图均衡化、降噪
library image_operations;

import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'image_exceptions.dart';

/// 裁剪图像边缘
///
/// 移除图像周围的指定像素边距
Uint8List cropEdges(Uint8List image, {int padding = 10}) {
  if (image.isEmpty) {
    throw ArgumentError(
        'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty');
  }

  img.Image? originalImage = img.decodeImage(image);

  if (originalImage == null) {
    throw ImageProcessingException(
        'IMAGE_PROCESSING_FAILED: Failed to decode image');
  }

  final width = originalImage.width;
  final height = originalImage.height;

  final startX = padding;
  final startY = padding;
  final endX = width - padding;
  final endY = height - padding;

  final cropped = img.copyCrop(
    originalImage,
    x: startX,
    y: startY,
    width: endX - startX,
    height: endY - startY,
  );

  return Uint8List.fromList(img.encodePng(cropped));
}

/// 转换为灰度图像
///
/// 将彩色图像转换为灰度图像
Uint8List toGrayscale(Uint8List image) {
  if (image.isEmpty) {
    throw ArgumentError(
        'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty');
  }

  img.Image? originalImage = img.decodeImage(image);

  if (originalImage == null) {
    throw ImageProcessingException(
        'IMAGE_PROCESSING_FAILED: Failed to decode image');
  }

  final grayscale = img.grayscale(originalImage);

  return Uint8List.fromList(img.encodePng(grayscale));
}

/// 直方图均衡化
///
/// 增强图像对比度
Uint8List histogramEqualize(Uint8List image) {
  if (image.isEmpty) {
    throw ArgumentError(
        'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty');
  }

  img.Image? originalImage = img.decodeImage(image);

  if (originalImage == null) {
    throw ImageProcessingException(
        'IMAGE_PROCESSING_FAILED: Failed to decode image');
  }

  // Calculate histogram
  final histogram = _calculateHistogram(originalImage);

  // Calculate CDF
  final cdf = <int>[];
  var sum = 0;
  for (final h in histogram) {
    sum += h;
    cdf.add(sum);
  }

  // Create mapping
  final mapping = <int>[];
  final total = cdf.last;
  for (final c in cdf) {
    mapping.add(((c * 255) / total).round());
  }

  // Apply mapping
  final equalized =
      img.Image(width: originalImage.width, height: originalImage.height);
  for (var y = 0; y < originalImage.height; y++) {
    for (var x = 0; x < originalImage.width; x++) {
      final pixel = originalImage.getPixel(x, y);
      final oldLuminance = (pixel.r + pixel.g + pixel.b) ~/ 3;
      final newLuminance = mapping[oldLuminance];
      equalized.setPixelRgba(
          x, y, newLuminance, newLuminance, newLuminance, pixel.a);
    }
  }

  return Uint8List.fromList(img.encodePng(equalized));
}

/// 小波降噪（使用中值滤波器实现）
///
/// 移除图像中的噪点
Uint8List waveletDenoise(Uint8List image, {double threshold = 25.0}) {
  if (image.isEmpty) {
    throw ArgumentError(
        'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty');
  }

  img.Image? originalImage = img.decodeImage(image);

  if (originalImage == null) {
    throw ImageProcessingException(
        'IMAGE_PROCESSING_FAILED: Failed to decode image');
  }

  final denoised =
      img.Image(width: originalImage.width, height: originalImage.height);
  final kernelSize = 3;
  final halfSize = kernelSize ~/ 2;

  for (var y = halfSize; y < originalImage.height - halfSize; y++) {
    for (var x = halfSize; x < originalImage.width - halfSize; x++) {
      final neighbors = <int>[];
      for (var ky = -halfSize; ky <= halfSize; ky++) {
        for (var kx = -halfSize; kx <= halfSize; kx++) {
          final pixel = originalImage.getPixel(x + kx, y + ky);
          neighbors.add((pixel.r + pixel.g + pixel.b) ~/ 3);
        }
      }
      neighbors.sort();
      final median = neighbors[neighbors.length ~/ 2];
      final originalPixel = originalImage.getPixel(x, y);
      denoised.setPixelRgba(x, y, median, median, median, originalPixel.a);
    }
  }

  return Uint8List.fromList(img.encodePng(denoised));
}

/// 计算直方图
List<int> _calculateHistogram(img.Image image) {
  final histogram = List.filled(256, 0);
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final pixel = image.getPixel(x, y);
      final luminance = (pixel.r + pixel.g + pixel.b) ~/ 3;
      histogram[luminance]++;
    }
  }
  return histogram;
}
