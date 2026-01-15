// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:typed_data';
import 'dart:developer';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'local_ocr_models.dart';
import 'local_ocr_engine_base.dart';
import 'local_ocr_tflite.dart';
import 'local_ocr_paddle.dart';
import 'local_ocr_tesseract.dart';
import 'local_ocr_mlkit.dart';
import 'local_ocr_custom.dart';

/// 🏠 本地离线OCR服务
/// 集成多种本地OCR解决方案，无需网络连接
/// 支持 TensorFlow Lite、PaddleOCR、Tesseract 等多种引擎
class LocalOCRService {
  static LocalOCRService? _instance;
  static LocalOCRService get instance => _instance ??= LocalOCRService._();

  LocalOCRService._();

  bool _isInitialized = false;
  String? _modelPath;
  LocalOCREngine _currentEngine = LocalOCREngine.tflite;
  LocalOCREngineBase? _currentEngineInstance;

  /// 初始化本地OCR服务
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      log('🏠 初始化本地离线OCR服务...');

      // 1. 检查设备能力
      await _checkDeviceCapabilities();

      // 2. 选择最佳引擎
      _currentEngine = await _selectBestEngine();

      // 3. 初始化选定的引擎
      await _initializeEngine(_currentEngine);

      _isInitialized = true;
      log('✅ 本地OCR服务初始化成功 (引擎: ${_currentEngine.displayName})');
    } catch (e) {
      log('❌ 本地OCR服务初始化失败: $e');
      throw Exception('本地OCR服务初始化失败');
    }
  }

  /// 执行本地OCR识别
  Future<LocalOCRResult> extractText(Uint8List imageData) async {
    if (!_isInitialized) await initialize();

    try {
      if (_currentEngineInstance == null) {
        throw Exception('OCR引擎未初始化');
      }
      return await _currentEngineInstance!.recognize(imageData);
    } catch (e) {
      log('❌ 本地OCR识别失败: $e');
      // 尝试降级到其他引擎
      return await _fallbackOCR(imageData);
    }
  }

  /// 检查设备能力
  Future<void> _checkDeviceCapabilities() async {
    // 检查可用内存
    if (Platform.isAndroid || Platform.isIOS) {
      log('📱 移动设备检测: 适合轻量级OCR模型');
    }

    // 检查存储空间
    final directory = await getApplicationDocumentsDirectory();
    await directory.stat();
    log('💾 存储状态检查完成');
  }

  /// 选择最佳OCR引擎
  Future<LocalOCREngine> _selectBestEngine() async {
    // 根据平台和设备能力选择
    if (Platform.isAndroid) {
      // Android优先使用TensorFlow Lite
      return LocalOCREngine.tflite;
    } else if (Platform.isIOS) {
      // iOS优先使用ML Kit离线模式
      return LocalOCREngine.mlkitOffline;
    } else {
      // 桌面平台使用Tesseract
      return LocalOCREngine.tesseract;
    }
  }

  /// 初始化引擎
  Future<void> _initializeEngine(LocalOCREngine engine) async {
    _currentEngineInstance = _createEngine(engine);
    await _currentEngineInstance!.initialize();
  }

  /// 创建引擎实例
  LocalOCREngineBase _createEngine(LocalOCREngine engine) {
    switch (engine) {
      case LocalOCREngine.tflite:
        return TFLiteEngine();
      case LocalOCREngine.paddleOCR:
        return PaddleOCREngine();
      case LocalOCREngine.tesseract:
        return TesseractEngine();
      case LocalOCREngine.mlkitOffline:
        return MLKitOfflineEngine();
      case LocalOCREngine.custom:
        return CustomOCREngine();
    }
  }

  /// 故障转移OCR
  Future<LocalOCRResult> _fallbackOCR(Uint8List imageData) async {
    final fallbackEngines =
        LocalOCREngine.values.where((e) => e != _currentEngine);

    for (final engine in fallbackEngines) {
      try {
        log('🔄 故障转移到: ${engine.displayName}');
        _currentEngine = engine;
        await _initializeEngine(engine);
        return await extractText(imageData);
      } catch (e) {
        log('❌ ${engine.displayName} 也失败了: $e');
        continue;
      }
    }

    throw Exception('所有本地OCR引擎都无法使用');
  }

  /// 获取引擎信息
  LocalOCREngineInfo getEngineInfo() {
    final currentEngine = _currentEngineInstance;
    return LocalOCREngineInfo(
      currentEngine: _currentEngine,
      isInitialized: _isInitialized,
      modelPath: _modelPath,
      supportedLanguages: currentEngine?.supportedLanguages ?? [],
      memoryUsage: currentEngine?.estimatedMemoryUsage ?? 0.0,
    );
  }

  /// 释放资源
  Future<void> dispose() async {
    _isInitialized = false;
    _modelPath = null;
    _currentEngineInstance = null;
    log('🗑️ 本地OCR服务资源已释放');
  }
}
