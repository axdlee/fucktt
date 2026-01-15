// ignore_for_file: prefer_final_fields, prefer_final_locals
// ignore_for_file: prefer_relative_imports
// ignore_for_file: prefer_const_declarations
import 'package:value_filter/abstract/i_image_processor.dart';
import 'package:value_filter/abstract/i_cache_manager.dart';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'image_operations.dart' as ops;
import 'image_compression.dart' as comp;
import 'image_utils.dart' as utils;

/// 图像处理器
///
/// 提供图像预处理流水线功能,支持缓存以提升性能
class ImageProcessor implements IImageProcessor {
  final ICacheManager _cacheManager;
  final _pipelineSteps = <ImageProcessStep>[];
  CompressionFormat _compressionFormat = CompressionFormat.webp;
  int _qualityLevel = 85;
  // 默认最大尺寸设置为 8192px（符合性能优化目标）
  int _maxDimension = 8192;

  /// 缓存TTL:1小时
  static const _cacheTTL = Duration(hours: 1);

  ImageProcessor(this._cacheManager);

  @override
  List<ImageProcessStep> get pipelineSteps => List.unmodifiable(_pipelineSteps);

  @override
  CompressionFormat get compressionFormat => _compressionFormat;

  @override
  int get qualityLevel => _qualityLevel;

  @override
  int get maxDimension => _maxDimension;

  @override
  void setQualityLevel(int level) {
    if (level < 0 || level > 100) {
      throw ArgumentError(
          'IMAGE_PROCESSING_INVALID_QUALITY: Level must be between 0 and 100');
    }
    _qualityLevel = level;
  }

  @override
  void setMaxDimension(int dimension) {
    if (dimension < 100 || dimension > 8192) {
      throw ArgumentError(
          'IMAGE_PROCESSING_INVALID_DIMENSION: Dimension must be between 100 and 8192');
    }
    _maxDimension = dimension;
  }

  @override
  Future<Uint8List> preprocess(Uint8List imageData) async {
    if (imageData.isEmpty) {
      throw ArgumentError(
          'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty');
    }
    final cacheKey = utils.generateCacheKey(
        imageData,
        _qualityLevel,
        _maxDimension,
        _compressionFormat.name,
        _pipelineSteps.map((s) => s.name).toList());
    final cached = _cacheManager.get<Uint8List>(cacheKey);
    if (cached != null) {
      return cached;
    }
    try {
      img.Image? originalImage = img.decodeImage(imageData);
      if (originalImage == null) {
        throw ImageProcessingException(
            'IMAGE_PROCESSING_FAILED: Failed to decode image');
      }
      // After null check, originalImage is guaranteed to be non-null
      final processedImage =
          utils.enforceMaxDimension(originalImage, _maxDimension);
      img.Image currentImage = processedImage;
      for (final step in _pipelineSteps) {
        currentImage = _applyStep(currentImage, step);
      }
      final compressed = comp.compressImage(currentImage,
          quality: _qualityLevel,
          format: _compressionFormat == CompressionFormat.webp
              ? comp.CompressionFormat.webp
              : _compressionFormat == CompressionFormat.jpeg
                  ? comp.CompressionFormat.jpeg
                  : comp.CompressionFormat.png);
      final result = Uint8List.fromList(compressed);
      await _cacheManager.put(cacheKey, result, ttl: _cacheTTL);
      return result;
    } catch (e) {
      throw ImageProcessingException(
          'IMAGE_PROCESSING_FAILED: ${e.toString()}');
    }
  }

  @override
  Future<List<Uint8List>> preprocessBatch(List<Uint8List> imageDataList) async {
    if (imageDataList.isEmpty) {
      throw ArgumentError(
          'IMAGE_PROCESSING_EMPTY_LIST: Image data list cannot be empty');
    }
    final results = <Uint8List>[];
    for (final imageData in imageDataList) {
      try {
        final processed = await preprocess(imageData);
        results.add(processed);
      } catch (e) {
        continue;
      }
    }
    return results;
  }

  @override
  Uint8List cropEdges(Uint8List image, {int padding = 10}) {
    return ops.cropEdges(image, padding: padding);
  }

  @override
  Uint8List toGrayscale(Uint8List image) {
    return ops.toGrayscale(image);
  }

  @override
  Uint8List histogramEqualize(Uint8List image) {
    return ops.histogramEqualize(image);
  }

  @override
  Uint8List waveletDenoise(Uint8List image, {double threshold = 0.1}) {
    return ops.waveletDenoise(image, threshold: threshold);
  }

  @override
  Future<Uint8List> compress(Uint8List image, int quality) async {
    if (image.isEmpty) {
      throw ArgumentError(
          'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty');
    }
    img.Image? originalImage = img.decodeImage(image);
    if (originalImage == null) {
      throw ImageProcessingException(
          'IMAGE_PROCESSING_FAILED: Failed to decode image');
    }
    return Uint8List.fromList(comp.compressImage(originalImage,
        quality: quality,
        format: _compressionFormat == CompressionFormat.webp
            ? comp.CompressionFormat.webp
            : _compressionFormat == CompressionFormat.jpeg
                ? comp.CompressionFormat.jpeg
                : comp.CompressionFormat.png));
  }

  @override
  Size getImageSize(Uint8List image) {
    final size = utils.getImageSize(image);
    return Size(width: size.width, height: size.height);
  }

  @override
  Future<ProcessedImageData> optimize(Uint8List image,
      {int targetSizeKB = 0}) async {
    if (image.isEmpty) {
      throw ArgumentError(
          'IMAGE_PROCESSING_EMPTY_IMAGE: Image data cannot be empty');
    }

    final stepsApplied = <ImageProcessStep>[];

    try {
      img.Image? currentImage = img.decodeImage(image);
      if (currentImage == null) {
        throw ImageProcessingException(
            'IMAGE_PROCESSING_FAILED: Failed to decode image');
      }

      // 步骤 1: 应用最大尺寸限制
      currentImage = utils.enforceMaxDimension(currentImage, _maxDimension);

      // 步骤 2: 边缘裁剪 (移除边缘像素)
      const cropPadding = 10;
      currentImage = _cropEdgesInternal(currentImage, cropPadding);
      stepsApplied.add(ImageProcessStep.cropEdges);

      // 步骤 3: 灰度转换
      currentImage = img.grayscale(currentImage);
      stepsApplied.add(ImageProcessStep.toGrayscale);

      // 步骤 4: 直方图均衡化 (增强对比度)
      currentImage = _histogramEqualizeInternal(currentImage);
      stepsApplied.add(ImageProcessStep.histogramEqualize);

      // 步骤 5: 小波降噪 (使用中值滤波器)
      currentImage = _waveletDenoiseInternal(currentImage);
      stepsApplied.add(ImageProcessStep.waveletDenoise);

      // 步骤 6: 压缩为 WebP 格式
      final compressedData = await compress(
        Uint8List.fromList(img.encodePng(currentImage)),
        _qualityLevel,
      );
      stepsApplied.add(ImageProcessStep.compress);

      // 返回处理后的图像数据
      return ProcessedImageData(
        imageData: compressedData,
        width: currentImage.width,
        height: currentImage.height,
        originalSize: image.length,
        compressedSize: compressedData.length,
        stepsApplied: stepsApplied,
        processedAt: DateTime.now(),
      );
    } catch (e) {
      throw ImageProcessingException(
          'IMAGE_OPTIMIZATION_FAILED: ${e.toString()}');
    }
  }

  /// 内部边缘裁剪方法
  img.Image _cropEdgesInternal(img.Image image, int padding) {
    if (image.width <= padding * 2 || image.height <= padding * 2) {
      return image; // 图像太小,跳过裁剪
    }

    return img.copyCrop(
      image,
      x: padding,
      y: padding,
      width: image.width - padding * 2,
      height: image.height - padding * 2,
    );
  }

  /// 内部直方图均衡化方法
  img.Image _histogramEqualizeInternal(img.Image image) {
    // 计算直方图
    final histogram = List.filled(256, 0);
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final luminance = pixel.r.toInt();
        histogram[luminance]++;
      }
    }

    // 计算累积分布函数 (CDF)
    final cdf = <int>[];
    var sum = 0;
    for (final h in histogram) {
      sum += h;
      cdf.add(sum);
    }

    // 创建映射表
    final mapping = <int>[];
    final total = cdf.last;
    for (final c in cdf) {
      mapping.add(((c * 255) / total).round());
    }

    // 应用映射
    final equalized = img.Image(width: image.width, height: image.height);
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final oldLuminance = pixel.r.toInt();
        final newLuminance = mapping[oldLuminance];
        equalized.setPixelRgb(x, y, newLuminance, newLuminance, newLuminance);
      }
    }

    return equalized;
  }

  /// 内部小波降噪方法 (使用 3x3 中值滤波器)
  img.Image _waveletDenoiseInternal(img.Image image) {
    final kernelSize = 3;
    final halfSize = kernelSize ~/ 2;
    final denoised = img.Image(width: image.width, height: image.height);

    // 复制边缘像素 (不处理)
    for (var y = 0; y < halfSize; y++) {
      for (var x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        denoised.setPixelRgb(
            x, y, pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt());
      }
    }
    for (var y = image.height - halfSize; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        denoised.setPixelRgb(
            x, y, pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt());
      }
    }
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < halfSize; x++) {
        final pixel = image.getPixel(x, y);
        denoised.setPixelRgb(
            x, y, pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt());
      }
      for (var x = image.width - halfSize; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        denoised.setPixelRgb(
            x, y, pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt());
      }
    }

    // 处理中心区域
    for (var y = halfSize; y < image.height - halfSize; y++) {
      for (var x = halfSize; x < image.width - halfSize; x++) {
        final neighbors = <int>[];
        for (var ky = -halfSize; ky <= halfSize; ky++) {
          for (var kx = -halfSize; kx <= halfSize; kx++) {
            final pixel = image.getPixel(x + kx, y + ky);
            neighbors.add(pixel.r.toInt());
          }
        }
        neighbors.sort();
        final median = neighbors[neighbors.length ~/ 2];
        denoised.setPixelRgb(x, y, median, median, median);
      }
    }

    return denoised;
  }

  img.Image _applyStep(img.Image image, ImageProcessStep step) {
    switch (step) {
      case ImageProcessStep.cropEdges:
        return image;
      case ImageProcessStep.toGrayscale:
        final grayscale = img.grayscale(image);
        _pipelineSteps.add(ImageProcessStep.toGrayscale);
        return grayscale;
      case ImageProcessStep.histogramEqualize:
        final histogram = _calculateHistogram(image);
        final equalized = _histogramEqualize(image, histogram);
        _pipelineSteps.add(ImageProcessStep.histogramEqualize);
        return equalized;
      case ImageProcessStep.waveletDenoise:
        return image;
      case ImageProcessStep.compress:
        _pipelineSteps.add(ImageProcessStep.compress);
        return image;
    }
  }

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

  img.Image _histogramEqualize(img.Image image, List<int> histogram) {
    final cdf = <int>[];
    var sum = 0;
    for (final h in histogram) {
      sum += h;
      cdf.add(sum);
    }
    final mapping = <int>[];
    final total = cdf.last;
    for (final c in cdf) {
      mapping.add(((c * 255) / total).round());
    }
    final equalized = img.Image(width: image.width, height: image.height);
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final oldLuminance = (pixel.r + pixel.g + pixel.b) ~/ 3;
        final newLuminance = mapping[oldLuminance];
        equalized.setPixelRgba(
            x, y, newLuminance, newLuminance, newLuminance, pixel.a);
      }
    }
    return equalized;
  }
}
