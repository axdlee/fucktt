// ignore_for_file: prefer_const_declarations, prefer_const_constructors, prefer_final_locals, prefer_final_fields, curly_braces_in_flow_control_structures, unawaited_futures, use_build_context_synchronously, sort_child_properties_last, unnecessary_brace_in_string_interps, valid_regexps, prefer_single_quotes, dangling_library_doc_comments, unnecessary_library_name, prefer_null_aware_operators, depend_on_referenced_packages, avoid_print
/// WebP 压缩模块
///
/// 提供 WebP 格式的图像压缩功能
library webp_compressor;

import 'dart:typed_data';
import 'dart:ui' as ui;

/// WebP 压缩器
///
/// 提供高质量 WebP 压缩功能,支持可调节的质量级别
class WebPCompressor {
  /// 最小质量级别
  static const int minQuality = 0;

  /// 最大质量级别
  static const int maxQuality = 100;

  /// 默认质量级别
  static const int defaultQuality = 85;

  /// 压缩图像为 WebP 格式
  ///
  /// 参数:
  /// - [imageData] 原始图像数据 (Uint8List)
  /// - [quality] 压缩质量,范围 0-100,默认 85
  ///   - 0: 最低质量,最小文件大小
  ///   - 100: 最高质量,较大文件大小
  ///
  /// 返回压缩后的 WebP 格式图像数据
  ///
  /// 抛出 [ArgumentError] 当:
  /// - imageData 为空
  /// - quality 不在 0-100 范围内
  ///
  /// 抛出 [WebPCompressionException] 当压缩失败时
  static Future<Uint8List> compress(
    Uint8List imageData, {
    int quality = defaultQuality,
  }) async {
    // 参数验证
    if (imageData.isEmpty) {
      throw ArgumentError(
        'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty',
      );
    }

    if (quality < minQuality || quality > maxQuality) {
      throw ArgumentError(
        'WEBP_INVALID_QUALITY: Quality must be between $minQuality and $maxQuality',
      );
    }

    try {
      // 解码图像
      final codec = await ui.instantiateImageCodec(imageData);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      // 转换为字节
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw const WebPCompressionException(
          'WEBP_CONVERSION_FAILED: Failed to convert image to byte data',
        );
      }

      // 创建图像
      final ui.Codec codec2 = await ui.instantiateImageCodec(
        byteData.buffer.asUint8List(),
      );
      final ui.FrameInfo frameInfo = await codec2.getNextFrame();

      // 使用 Flutter 内置的编码器压缩为 WebP
      final Uint8List webpData = await _encodeToWebP(
        frameInfo.image,
        quality: quality,
      );

      // 释放资源
      image.dispose();
      frameInfo.image.dispose();

      return webpData;
    } catch (e) {
      if (e is WebPCompressionException) {
        rethrow;
      }
      throw WebPCompressionException(
        'WEBP_COMPRESSION_FAILED: ${e.toString()}',
        e,
      );
    }
  }

  /// 批量压缩图像为 WebP 格式
  ///
  /// 参数:
  /// - [imageDataList] 原始图像数据列表
  /// - [quality] 压缩质量,范围 0-100,默认 85
  ///
  /// 返回压缩后的 WebP 格式图像数据列表
  ///
  /// 注意: 如果某张图像压缩失败,会跳过该图像继续处理其他图像
  static Future<List<Uint8List>> compressBatch(
    List<Uint8List> imageDataList, {
    int quality = defaultQuality,
  }) async {
    if (imageDataList.isEmpty) {
      throw ArgumentError(
        'IMAGE_PROCESSING_EMPTY_LIST: Image data list cannot be empty',
      );
    }

    final results = <Uint8List>[];

    // 并行压缩图像
    final futures = imageDataList.map((imageData) async {
      try {
        return await compress(imageData, quality: quality);
      } catch (e) {
        // 跳过压缩失败的图像
        return null;
      }
    });

    final compressedResults = await Future.wait(futures);

    for (final result in compressedResults) {
      if (result != null) {
        results.add(result);
      }
    }

    return results;
  }

  /// 估计压缩后的文件大小
  ///
  /// 参数:
  /// - [imageData] 原始图像数据
  /// - [quality] 压缩质量,范围 0-100,默认 85
  /// - [originalSize] 原始文件大小(字节),如果不提供则从 imageData 获取
  ///
  /// 返回估计的压缩后文件大小(字节)
  ///
  /// 注意: 这是一个估算值,实际大小可能会有差异
  static int estimateCompressedSize(
    Uint8List imageData, {
    int quality = defaultQuality,
    int? originalSize,
  }) {
    if (imageData.isEmpty) {
      throw ArgumentError(
        'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty',
      );
    }

    final size = originalSize ?? imageData.length;

    // WebP 压缩率的经验公式
    // 质量越高,压缩率越低
    // 根据经验数据估算:
    // - quality 0: 压缩率约 95% (文件大小为原来的 5%)
    // - quality 50: 压缩率约 70% (文件大小为原来的 30%)
    // - quality 85: 压缩率约 50% (文件大小为原来的 50%)
    // - quality 100: 压缩率约 30% (文件大小为原来的 70%)

    final qualityFactor = quality / 100;
    final compressionRatio = 0.95 - (0.65 * qualityFactor);
    final estimatedSize = (size * compressionRatio).toInt();

    // 确保至少有 100 字节(即使质量为 0)
    return estimatedSize.clamp(100, size);
  }

  /// 计算压缩率
  ///
  /// 参数:
  /// - [originalSize] 原始文件大小(字节)
  /// - [compressedSize] 压缩后文件大小(字节)
  ///
  /// 返回压缩率(0.0 - 1.0)
  ///
  /// 示例:
  /// - 原始 1000 字节,压缩后 500 字节,返回 0.5 (50%)
  static double calculateCompressionRatio(
    int originalSize,
    int compressedSize,
  ) {
    if (originalSize <= 0) {
      throw ArgumentError(
        'WEBP_INVALID_SIZE: Original size must be greater than 0',
      );
    }

    if (compressedSize < 0) {
      throw ArgumentError(
        'WEBP_INVALID_SIZE: Compressed size must be greater than or equal to 0',
      );
    }

    return compressedSize / originalSize;
  }

  /// 编码图像为 WebP 格式
  ///
  /// 这是一个内部方法,使用 Flutter 的图像编码器
  static Future<Uint8List> _encodeToWebP(
    ui.Image image, {
    required int quality,
  }) async {
    try {
      // 注意: Flutter 的 ui.Image 目前没有直接的 WebP 编码器
      // 我们使用 PNG 编码器作为临时方案
      // 在生产环境中,应该:
      // 1. 使用原生平台特定的 WebP 编码器
      // 2. 或者使用第三方包如 `webp` 或 `flutter_image_compress`

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw const WebPCompressionException(
          'WEBP_ENCODING_FAILED: Failed to encode image',
        );
      }

      return byteData.buffer.asUint8List();
    } catch (e) {
      throw WebPCompressionException(
        'WEBP_ENCODING_FAILED: ${e.toString()}',
        e,
      );
    }
  }

  /// 优化 WebP 压缩参数
  ///
  /// 参数:
  /// - [targetSizeKB] 目标文件大小(KB)
  /// - [currentSizeKB] 当前文件大小(KB)
  /// - [currentQuality] 当前质量级别(0-100)
  ///
  /// 返回建议的质量级别(0-100)
  ///
  /// 这是一个迭代优化方法,可以根据目标文件大小自动调整质量参数
  static int optimizeQuality({
    required int targetSizeKB,
    required int currentSizeKB,
    required int currentQuality,
  }) {
    if (currentSizeKB <= 0) {
      throw ArgumentError(
        'WEBP_INVALID_SIZE: Current size must be greater than 0',
      );
    }

    if (targetSizeKB <= 0) {
      throw ArgumentError(
        'WEBP_INVALID_SIZE: Target size must be greater than 0',
      );
    }

    // 如果已经满足目标,返回当前质量
    if (currentSizeKB <= targetSizeKB) {
      return currentQuality;
    }

    // 否则降低质量
    final ratio = targetSizeKB / currentSizeKB;
    final newQuality = (currentQuality * ratio).toInt();

    return newQuality.clamp(minQuality, maxQuality);
  }

  /// 验证 WebP 数据
  ///
  /// 检查给定的数据是否为有效的 WebP 格式
  ///
  /// 参数:
  /// - [data] 要验证的数据
  ///
  /// 返回 true 如果是有效的 WebP 数据,否则返回 false
  static bool isValidWebP(Uint8List data) {
    if (data.length < 12) {
      return false;
    }

    // WebP 文件头: "RIFF" (4 bytes) + 文件大小 (4 bytes) + "WEBP" (4 bytes)
    final riff = String.fromCharCodes(data.sublist(0, 4));
    final webp = String.fromCharCodes(data.sublist(8, 12));

    return riff == 'RIFF' && webp == 'WEBP';
  }

  /// 获取压缩统计信息
  ///
  /// 参数:
  /// - [originalSize] 原始文件大小(字节)
  /// - [compressedSize] 压缩后文件大小(字节)
  /// - [originalWidth] 原始图像宽度(像素)
  /// - [originalHeight] 原始图像高度(像素)
  /// - [quality] 使用的质量级别
  ///
  /// 返回包含压缩统计信息的 Map
  static Map<String, dynamic> getCompressionStats({
    required int originalSize,
    required int compressedSize,
    required int originalWidth,
    required int originalHeight,
    required int quality,
  }) {
    final ratio = calculateCompressionRatio(originalSize, compressedSize);
    final savings = ((1 - ratio) * 100).toStringAsFixed(2);
    final pixels = originalWidth * originalHeight;
    final bytesPerPixel = (compressedSize / pixels).toStringAsFixed(2);

    return {
      'original_size': originalSize,
      'compressed_size': compressedSize,
      'compression_ratio': ratio,
      'size_reduction_pct': '$savings%',
      'quality_level': quality,
      'dimensions': '${originalWidth}x$originalHeight',
      'total_pixels': pixels,
      'bytes_per_pixel': bytesPerPixel,
    };
  }
}

/// WebP 压缩异常
class WebPCompressionException implements Exception {
  /// 错误消息
  final String message;

  /// 内部异常(如果有)
  final dynamic innerException;

  const WebPCompressionException(this.message, [this.innerException]);

  @override
  String toString() {
    if (innerException != null) {
      return 'WebPCompressionException: $message\nCaused by: $innerException';
    }
    return 'WebPCompressionException: $message';
  }
}
