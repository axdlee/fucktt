// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// T113 [US3]: MockImageProcessor
// 用途：为测试提供可控的ImageProcessor模拟对象

import 'dart:typed_data';
import '../../lib/abstract/i_image_processor.dart';

/// MockImageProcessor - 用于测试的图像处理模拟
class MockImageProcessor implements IImageProcessor {
  List<ImageProcessStep> _pipelineSteps = [
    ImageProcessStep.cropEdges,
    ImageProcessStep.toGrayscale,
    ImageProcessStep.histogramEqualize,
    ImageProcessStep.waveletDenoise,
    ImageProcessStep.compress,
  ];
  CompressionFormat _compressionFormat = CompressionFormat.webp;
  int _qualityLevel = 80;
  int _maxDimension = 8192;

  // 可配置的行为
  bool shouldThrowOnPreprocess = false;
  bool shouldThrowOnCompress = false;
  bool shouldThrowOnOptimize = false;
  Exception? preprocessException;
  Exception? compressException;
  Exception? optimizeException;

  // 记录操作历史
  final List<String> operationHistory = [];
  int preprocessCount = 0;
  int compressCount = 0;
  int optimizeCount = 0;

  MockImageProcessor({
    List<ImageProcessStep>? pipelineSteps,
    CompressionFormat? compressionFormat,
    int? qualityLevel,
    int? maxDimension,
  }) {
    if (pipelineSteps != null) _pipelineSteps = pipelineSteps;
    if (compressionFormat != null) _compressionFormat = compressionFormat;
    if (qualityLevel != null) _qualityLevel = qualityLevel;
    if (maxDimension != null) _maxDimension = maxDimension;
  }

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
      throw ArgumentError('Quality level must be between 0 and 100');
    }
    _qualityLevel = level;
  }

  @override
  void setMaxDimension(int dimension) {
    if (dimension < 100 || dimension > 8192) {
      throw ArgumentError('Max dimension must be between 100 and 8192');
    }
    _maxDimension = dimension;
  }

  @override
  Future<Uint8List> preprocess(Uint8List imageData) async {
    if (imageData.isEmpty) {
      throw ArgumentError('Image data cannot be empty');
    }

    if (shouldThrowOnPreprocess) {
      throw preprocessException ??
          ImageProcessingException('Mock preprocess error');
    }

    preprocessCount++;
    operationHistory.add('preprocess');

    // 模拟处理延迟
    await Future.delayed(const Duration(milliseconds: 50));

    // 返回模拟处理后的数据（简单地返回原数据）
    return Uint8List.fromList(imageData);
  }

  @override
  Future<List<Uint8List>> preprocessBatch(List<Uint8List> imageDataList) async {
    if (imageDataList.isEmpty) {
      throw ArgumentError('Image data list cannot be empty');
    }

    final results = <Uint8List>[];
    for (final imageData in imageDataList) {
      final processed = await preprocess(imageData);
      results.add(processed);
    }

    operationHistory.add('preprocessBatch:${imageDataList.length}');
    return results;
  }

  @override
  Uint8List cropEdges(Uint8List image, {int padding = 10}) {
    if (image.isEmpty) {
      throw ArgumentError('Image data cannot be empty');
    }

    operationHistory.add('cropEdges:padding=$padding');

    // 模拟裁切：返回原数据
    return Uint8List.fromList(image);
  }

  @override
  Uint8List toGrayscale(Uint8List image) {
    if (image.isEmpty) {
      throw ArgumentError('Image data cannot be empty');
    }

    operationHistory.add('toGrayscale');

    // 模拟灰度转换：返回原数据
    return Uint8List.fromList(image);
  }

  @override
  Uint8List histogramEqualize(Uint8List image) {
    if (image.isEmpty) {
      throw ArgumentError('Image data cannot be empty');
    }

    operationHistory.add('histogramEqualize');

    // 模拟直方图均衡：返回原数据
    return Uint8List.fromList(image);
  }

  @override
  Uint8List waveletDenoise(Uint8List image, {double threshold = 0.1}) {
    if (image.isEmpty) {
      throw ArgumentError('Image data cannot be empty');
    }

    operationHistory.add('waveletDenoise:threshold=$threshold');

    // 模拟小波去噪：返回原数据
    return Uint8List.fromList(image);
  }

  @override
  Future<Uint8List> compress(Uint8List image, int quality) async {
    if (image.isEmpty) {
      throw ArgumentError('Image data cannot be empty');
    }
    if (quality < 0 || quality > 100) {
      throw ArgumentError('Quality must be between 0 and 100');
    }

    if (shouldThrowOnCompress) {
      throw compressException ??
          ImageProcessingException('Mock compress error');
    }

    compressCount++;
    operationHistory.add('compress:quality=$quality');

    // 模拟压缩延迟
    await Future.delayed(const Duration(milliseconds: 30));

    // 模拟压缩：返回稍小的数据
    final compressedSize = (image.length * (quality / 100)).toInt();
    return Uint8List.fromList(
        image.sublist(0, compressedSize.clamp(1, image.length)));
  }

  @override
  Future<ProcessedImageData> optimize(Uint8List imageData) async {
    if (imageData.isEmpty) {
      throw ArgumentError('Image data cannot be empty');
    }

    if (shouldThrowOnOptimize) {
      throw optimizeException ??
          ImageProcessingException('Mock optimize error');
    }

    optimizeCount++;
    operationHistory.add('optimize');

    // 模拟完整流水线
    var processedData = imageData;
    final stepsApplied = <ImageProcessStep>[];

    for (final step in _pipelineSteps) {
      switch (step) {
        case ImageProcessStep.cropEdges:
          processedData = cropEdges(processedData);
          stepsApplied.add(step);
          break;
        case ImageProcessStep.toGrayscale:
          processedData = toGrayscale(processedData);
          stepsApplied.add(step);
          break;
        case ImageProcessStep.histogramEqualize:
          processedData = histogramEqualize(processedData);
          stepsApplied.add(step);
          break;
        case ImageProcessStep.waveletDenoise:
          processedData = waveletDenoise(processedData);
          stepsApplied.add(step);
          break;
        case ImageProcessStep.compress:
          processedData = await compress(processedData, _qualityLevel);
          stepsApplied.add(step);
          break;
      }
    }

    return ProcessedImageData(
      imageData: processedData,
      width: 1024, // 模拟尺寸
      height: 768,
      originalSize: imageData.length,
      compressedSize: processedData.length,
      stepsApplied: stepsApplied,
      processedAt: DateTime.now(),
    );
  }

  @override
  Size getImageSize(Uint8List imageData) {
    if (imageData.isEmpty) {
      throw ArgumentError('Image data cannot be empty');
    }

    operationHistory.add('getImageSize');

    // 返回模拟尺寸
    return const Size(width: 1024, height: 768);
  }

  // 测试辅助方法

  /// 重置处理器
  void reset() {
    _pipelineSteps = [
      ImageProcessStep.cropEdges,
      ImageProcessStep.toGrayscale,
      ImageProcessStep.histogramEqualize,
      ImageProcessStep.waveletDenoise,
      ImageProcessStep.compress,
    ];
    _compressionFormat = CompressionFormat.webp;
    _qualityLevel = 80;
    _maxDimension = 8192;
    shouldThrowOnPreprocess = false;
    shouldThrowOnCompress = false;
    shouldThrowOnOptimize = false;
    preprocessException = null;
    compressException = null;
    optimizeException = null;
    operationHistory.clear();
    preprocessCount = 0;
    compressCount = 0;
    optimizeCount = 0;
  }

  /// 设置处理流水线
  void setPipeline(List<ImageProcessStep> steps) {
    _pipelineSteps = List.from(steps);
  }

  /// 获取操作历史
  List<String> getOperationHistory() => List.unmodifiable(operationHistory);

  /// 清除操作历史
  void clearOperationHistory() => operationHistory.clear();

  /// 模拟处理成功
  Future<ProcessedImageData> mockProcessSuccess(Uint8List imageData) async {
    return ProcessedImageData(
      imageData: imageData,
      width: 1024,
      height: 768,
      originalSize: imageData.length,
      compressedSize: (imageData.length * 0.7).toInt(),
      stepsApplied: _pipelineSteps,
      processedAt: DateTime.now(),
    );
  }

  /// 模拟处理失败
  void mockProcessFailure(String errorMessage) {
    shouldThrowOnOptimize = true;
    optimizeException = ImageProcessingException(errorMessage);
  }
}
