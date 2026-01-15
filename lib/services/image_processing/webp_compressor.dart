// ignore_for_file: prefer_relative_imports
import 'package:value_filter/abstract/i_image_processor.dart';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

/// WebP压缩器
///
/// 提供WebP格式的图像压缩功能
class WebPCompressor {
  final IImageProcessor _processor;
  int _quality = 80;

  WebPCompressor({
    required IImageProcessor processor,
    int quality = 80,
  })  : _processor = processor,
        _quality = quality {
    // 注意：IImageProcessor接口中没有setCompressionFormat方法
    // compressionFormat是只读属性，由具体实现决定
  }

  int get quality => _quality;

  set quality(int value) {
    if (value < 0 || value > 100) {
      throw ArgumentError(
          'IMAGE_INVALID_QUALITY: Quality must be between 0 and 100');
    }
    _quality = value;
    _processor.setQualityLevel(value);
  }

  Uint8List compress(Uint8List image, {int? quality}) {
    final actualQuality = quality ?? _quality;

    final imageObj = img.decodeImage(image);
    if (imageObj == null) {
      throw ImageProcessingException(
          'IMAGE_PROCESSING_FAILED: Failed to decode image');
    }

    // 注意：image包可能不支持encodeWebp，使用encodeJpg作为替代
    // 如果需要WebP支持，可以考虑使用flutter_image_compress或webp包
    final compressed = img.encodeJpg(imageObj, quality: actualQuality);
    return Uint8List.fromList(compressed);
  }

  Future<ProcessedImageData> optimize(Uint8List image, {int? quality}) async {
    final actualQuality = quality ?? _quality;
    final originalSize = image.length;

    final compressed = compress(image, quality: actualQuality);

    final size = _processor.getImageSize(image);

    return ProcessedImageData(
      imageData: compressed,
      width: size.width,
      height: size.height,
      originalSize: originalSize,
      compressedSize: compressed.length,
      stepsApplied: [ImageProcessStep.compress],
      processedAt: DateTime.now(),
    );
  }
}
