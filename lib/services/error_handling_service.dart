// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:async';
import 'dart:developer';
import 'package:flutter/foundation.dart';

// 向后兼容的导出
export 'error/error_models.dart';

import 'error/error_models.dart';
import 'error/error_recorder.dart';
import 'error/error_storage.dart';
import 'error/error_statistics.dart';

/// 错误处理和异常管理服务
/// Facade 模式 - 统一对外接口，内部委托给专门的子模块
class ErrorHandlingService {
  static final ErrorHandlingService _instance =
      ErrorHandlingService._internal();
  factory ErrorHandlingService() => _instance;
  ErrorHandlingService._internal() {
    _errorRecorder = ErrorRecorder(onErrorRecorded: _onErrorRecorded);
  }

  static const int maxErrorHistory = 500;

  final List<AppError> _errorHistory = [];
  final StreamController<AppError> _errorStreamController =
      StreamController.broadcast();

  late final ErrorRecorder _errorRecorder;
  final ErrorStorage _errorStorage = ErrorStorage();
  final ErrorStatistics _errorStatistics = ErrorStatistics();

  /// 错误流，用于监听新错误
  Stream<AppError> get errorStream => _errorStreamController.stream;

  /// 获取错误历史
  List<AppError> get errorHistory => List.unmodifiable(_errorHistory);

  /// 初始化错误处理服务
  Future<void> initialize() async {
    // 设置全局错误处理
    FlutterError.onError = _handleFlutterError;

    // 设置Zone错误处理
    runZonedGuarded(() {
      // 应用启动代码会在这里执行
    }, _handleZoneError);

    // 加载历史错误日志
    await _loadErrorHistory();

    if (kDebugMode) {
      log('🛡️ 错误处理服务已初始化');
    }
  }

  /// 处理Flutter框架错误
  void _handleFlutterError(FlutterErrorDetails details) {
    _errorRecorder.recordSystemError(
      details.exception.toString(),
      stackTrace: details.stack,
      source: 'FlutterFramework',
      details: details.summary.toString(),
    );

    // 在debug模式下打印到控制台
    if (kDebugMode) {
      FlutterError.presentError(details);
    }
  }

  /// 处理Zone错误
  void _handleZoneError(Object error, StackTrace stackTrace) {
    _errorRecorder.recordSystemError(
      error.toString(),
      stackTrace: stackTrace,
      source: 'Zone',
    );
  }

  /// 错误记录回调
  void _onErrorRecorded(AppError error) {
    _errorHistory.add(error);
    _errorStreamController.add(error);

    // 限制错误历史长度
    if (_errorHistory.length > maxErrorHistory) {
      _errorHistory.removeAt(0);
    }

    // 保存到本地存储
    _errorStorage.saveErrorToStorage(error);

    // 根据严重程度处理
    _handleErrorBySeverity(error);

    if (kDebugMode) {
      log('❌ 错误记录: [${error.type.name}] ${error.message}');
    }
  }

  /// 记录错误
  void recordError(AppError error) {
    _errorRecorder.recordError(error);
  }

  /// 记录网络错误
  void recordNetworkError(
    String message, {
    String? details,
    int? statusCode,
    String? url,
  }) {
    _errorRecorder.recordNetworkError(
      message,
      details: details,
      statusCode: statusCode,
      url: url,
    );
  }

  /// 记录AI服务错误
  void recordAIError(
    String message, {
    String? providerId,
    String? model,
    String? details,
  }) {
    _errorRecorder.recordAIError(
      message,
      providerId: providerId,
      model: model,
      details: details,
    );
  }

  /// 记录存储错误
  void recordStorageError(
    String message, {
    String? operation,
    String? key,
    String? details,
  }) {
    _errorRecorder.recordStorageError(
      message,
      operation: operation,
      key: key,
      details: details,
    );
  }

  /// 记录验证错误
  void recordValidationError(
    String message, {
    String? field,
    dynamic value,
    String? details,
  }) {
    _errorRecorder.recordValidationError(
      message,
      field: field,
      value: value,
      details: details,
    );
  }

  /// 记录权限错误
  void recordPermissionError(
    String message, {
    String? permission,
    String? details,
  }) {
    _errorRecorder.recordPermissionError(
      message,
      permission: permission,
      details: details,
    );
  }

  /// 处理异常并返回用户友好的错误信息
  String handleException(dynamic exception, {String? operation}) {
    return _errorRecorder.handleException(exception, operation: operation);
  }

  /// 获取错误统计
  Map<String, dynamic> getErrorStatistics({int days = 7}) {
    return _errorStatistics.getErrorStatistics(_errorHistory, days: days);
  }

  /// 清理错误日志
  Future<void> clearErrorHistory({int? keepDays}) async {
    if (keepDays != null) {
      final cutoffDate = DateTime.now().subtract(Duration(days: keepDays));
      _errorHistory
          .removeWhere((error) => error.timestamp.isBefore(cutoffDate));
    } else {
      _errorHistory.clear();
    }

    await _errorStorage.saveErrorHistory(_errorHistory);
  }

  /// 导出错误日志
  Future<String> exportErrorLogs() async {
    return await _errorStorage.exportErrorLogs(_errorHistory);
  }

  /// 获取关键错误
  List<AppError> getCriticalErrors() {
    return _errorStatistics.getCriticalErrors(_errorHistory);
  }

  /// 获取高级错误
  List<AppError> getHighSeverityErrors() {
    return _errorStatistics.getHighSeverityErrors(_errorHistory);
  }

  /// 按类型过滤错误
  List<AppError> filterByType(ErrorType type) {
    return _errorStatistics.filterByType(_errorHistory, type);
  }

  /// 按严重程度过滤错误
  List<AppError> filterBySeverity(ErrorSeverity severity) {
    return _errorStatistics.filterBySeverity(_errorHistory, severity);
  }

  /// 获取最近的N个错误
  List<AppError> getRecentErrors(int count) {
    return _errorStatistics.getRecentErrors(_errorHistory, count);
  }

  /// 生成错误报告
  Map<String, dynamic> generateErrorReport() {
    return _errorStatistics.generateReport(_errorHistory);
  }

  /// 根据严重程度处理错误
  void _handleErrorBySeverity(AppError error) {
    switch (error.severity) {
      case ErrorSeverity.critical:
        _showCriticalErrorDialog(error);
        break;
      case ErrorSeverity.high:
        _showErrorSnackBar(error);
        break;
      case ErrorSeverity.medium:
      case ErrorSeverity.low:
        break;
    }
  }

  /// 显示关键错误对话框
  void _showCriticalErrorDialog(AppError error) {
    if (kDebugMode) {
      log('🚨 关键错误: ${error.message}');
    }
  }

  /// 显示错误SnackBar
  void _showErrorSnackBar(AppError error) {
    if (kDebugMode) {
      log('⚠️ 错误提示: ${error.message}');
    }
  }

  /// 加载历史错误日志
  Future<void> _loadErrorHistory() async {
    final errors = await _errorStorage.loadErrorHistory();
    if (errors.isNotEmpty) {
      _errorHistory.addAll(errors);
    }
  }

  /// 释放资源
  void dispose() {
    _errorStreamController.close();
  }
}
