// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:typed_data';

/// 图像处理步骤
enum ImageProcessStep {
  cropEdges,
  toGrayscale,
  histogramEqualize,
  waveletDenoise,
  compress,
}

/// 压缩格式
enum CompressionFormat {
  jpeg,
  png,
  webp,
}

/// 处理后的图像数据和元数据
class ProcessedImageData {
  final Uint8List imageData;
  final int width;
  final int height;
  final int originalSize;
  final int compressedSize;
  final List<ImageProcessStep> stepsApplied;
  final DateTime processedAt;

  ProcessedImageData({
    required this.imageData,
    required this.width,
    required this.height,
    required this.originalSize,
    required this.compressedSize,
    required this.stepsApplied,
    required this.processedAt,
  });

  double get compressionRatio =>
      originalSize > 0 ? compressedSize / originalSize : 0.0;
}

/// 图像处理接口
abstract class IImageProcessor {
  /// 获取处理步骤列表
  List<ImageProcessStep> get pipelineSteps;

  /// 获取压缩格式
  CompressionFormat get compressionFormat;

  /// 获取质量级别(0-100)
  int get qualityLevel;

  /// 获取最大尺寸(像素)
  int get maxDimension;

  /// 设置质量级别
  ///
  /// 参数 [level] 质量级别(0-100)
  /// 抛出 [ArgumentError] 如果level不在0-100范围内
  void setQualityLevel(int level);

  /// 设置最大尺寸
  ///
  /// 参数 [dimension] 最大尺寸(像素)
  /// 抛出 [ArgumentError] 如果dimension不在100-8192范围内
  void setMaxDimension(int dimension);

  /// 预处理图像
  ///
  /// 参数 [imageData] 原始图像数据
  /// 返回 [Future<Uint8List>] 处理后的图像数据
  /// 抛出 [ArgumentError] 如果imageData为空
  /// 抛出 [ImageProcessingException] 如果处理失败
  Future<Uint8List> preprocess(Uint8List imageData);

  /// 批量预处理图像
  ///
  /// 参数 [imageDataList] 原始图像数据列表
  /// 返回 [Future<List<Uint8List>>] 处理后的图像数据列表
  /// 抛出 [ArgumentError] 如果imageDataList为空
  /// 抛出 [ImageProcessingException] 如果处理失败
  Future<List<Uint8List>> preprocessBatch(List<Uint8List> imageDataList);

  /// 裁切边缘
  ///
  /// 参数 [image] 图像数据
  /// 参数 [padding] 边距(像素), 默认10
  /// 返回 [Uint8List] 裁切后的图像数据
  /// 抛出 [ArgumentError] 如果image为空
  Uint8List cropEdges(Uint8List image, {int padding = 10});

  /// 转换为灰度图
  ///
  /// 参数 [image] 图像数据
  /// 返回 [Uint8List] 灰度图数据
  /// 抛出 [ArgumentError] 如果image为空
  Uint8List toGrayscale(Uint8List image);

  /// 直方图均衡
  ///
  /// 参数 [image] 图像数据
  /// 返回 [Uint8List] 均衡后的图像数据
  /// 抛出 [ArgumentError] 如果image为空
  Uint8List histogramEqualize(Uint8List image);

  /// 小波去噪
  ///
  /// 参数 [image] 图像数据
  /// 参数 [threshold] 阈值, 默认0.1
  /// 返回 [Uint8List] 去噪后的图像数据
  /// 抛出 [ArgumentError] 如果image为空
  Uint8List waveletDenoise(Uint8List image, {double threshold = 0.1});

  /// 压缩图像
  ///
  /// 参数 [image] 图像数据
  /// 参数 [quality] 质量级别(0-100)
  /// 返回 [Future<Uint8List>] 压缩后的图像数据
  /// 抛出 [ArgumentError] 如果image为空或quality不在0-100范围内
  Future<Uint8List> compress(Uint8List image, int quality);

  /// 优化图像(执行完整流水线)
  ///
  /// 参数 [imageData] 原始图像数据
  /// 返回 [Future<ProcessedImageData>] 优化后的图像数据和元数据
  /// 抛出 [ArgumentError] 如果imageData为空
  /// 抛出 [ImageProcessingException] 如果处理失败
  Future<ProcessedImageData> optimize(Uint8List imageData);

  /// 获取图像尺寸
  ///
  /// 参数 [imageData] 图像数据
  /// 返回 [Size] 图像尺寸
  /// 抛出 [ArgumentError] 如果imageData为空
  /// 抛出 [ImageProcessingException] 如果无法解析
  Size getImageSize(Uint8List imageData);
}

/// 图像尺寸
class Size {
  final int width;
  final int height;

  const Size({
    required this.width,
    required this.height,
  });
}

/// 图像处理异常
class ImageProcessingException implements Exception {
  final String message;
  final dynamic innerException;

  ImageProcessingException(this.message, [this.innerException]);

  @override
  String toString() => 'ImageProcessingException: $message';
}
