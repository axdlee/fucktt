// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: unnecessary_brace_in_string_interps
import 'dart:async';
import 'dart:io';
import 'error_models.dart';

/// 错误记录器
/// 负责各类错误的记录和基本处理
class ErrorRecorder {
  final void Function(AppError) _onErrorRecorded;

  ErrorRecorder({required void Function(AppError) onErrorRecorded})
      : _onErrorRecorded = onErrorRecorded;

  /// 记录通用错误
  void recordError(AppError error) {
    _onErrorRecorded(error);
  }

  /// 记录网络错误
  AppError recordNetworkError(
    String message, {
    String? details,
    int? statusCode,
    String? url,
  }) {
    final error = AppError(
      id: _generateErrorId(),
      type: ErrorType.network,
      severity: _getNetworkErrorSeverity(statusCode),
      message: message,
      details: details,
      context: {
        'statusCode': statusCode,
        'url': url,
      },
    );

    recordError(error);
    return error;
  }

  /// 记录AI服务错误
  AppError recordAIError(
    String message, {
    String? providerId,
    String? model,
    String? details,
  }) {
    final error = AppError(
      id: _generateErrorId(),
      type: ErrorType.ai,
      severity: ErrorSeverity.medium,
      message: message,
      details: details,
      context: {
        'providerId': providerId,
        'model': model,
      },
    );

    recordError(error);
    return error;
  }

  /// 记录存储错误
  AppError recordStorageError(
    String message, {
    String? operation,
    String? key,
    String? details,
  }) {
    final error = AppError(
      id: _generateErrorId(),
      type: ErrorType.storage,
      severity: ErrorSeverity.high,
      message: message,
      details: details,
      context: {
        'operation': operation,
        'key': key,
      },
    );

    recordError(error);
    return error;
  }

  /// 记录验证错误
  AppError recordValidationError(
    String message, {
    String? field,
    dynamic value,
    String? details,
  }) {
    final error = AppError(
      id: _generateErrorId(),
      type: ErrorType.validation,
      severity: ErrorSeverity.low,
      message: message,
      details: details,
      context: {
        'field': field,
        'value': value?.toString(),
      },
    );

    recordError(error);
    return error;
  }

  /// 记录权限错误
  AppError recordPermissionError(
    String message, {
    String? permission,
    String? details,
  }) {
    final error = AppError(
      id: _generateErrorId(),
      type: ErrorType.permission,
      severity: ErrorSeverity.high,
      message: message,
      details: details,
      context: {
        'permission': permission,
      },
    );

    recordError(error);
    return error;
  }

  /// 记录系统错误
  AppError recordSystemError(
    String message, {
    StackTrace? stackTrace,
    String? source,
    String? details,
  }) {
    final error = AppError(
      id: _generateErrorId(),
      type: ErrorType.system,
      severity: ErrorSeverity.high,
      message: message,
      stackTrace: stackTrace,
      details: details,
      context: {
        'source': source,
      },
    );

    recordError(error);
    return error;
  }

  /// 处理异常并返回用户友好的错误信息
  String handleException(dynamic exception, {String? operation}) {
    String userMessage;
    ErrorType errorType;
    ErrorSeverity severity;

    if (exception is SocketException) {
      userMessage = '网络连接失败，请检查网络设置';
      errorType = ErrorType.network;
      severity = ErrorSeverity.medium;
    } else if (exception is TimeoutException) {
      userMessage = '操作超时，请稍后重试';
      errorType = ErrorType.network;
      severity = ErrorSeverity.medium;
    } else if (exception is FormatException) {
      userMessage = '数据格式错误';
      errorType = ErrorType.validation;
      severity = ErrorSeverity.low;
    } else if (exception is FileSystemException) {
      userMessage = '文件操作失败';
      errorType = ErrorType.storage;
      severity = ErrorSeverity.high;
    } else {
      userMessage = '未知错误，请联系技术支持';
      errorType = ErrorType.unknown;
      severity = ErrorSeverity.medium;
    }

    final error = AppError(
      id: _generateErrorId(),
      type: errorType,
      severity: severity,
      message: exception.toString(),
      context: {
        'operation': operation,
        'userMessage': userMessage,
      },
    );

    recordError(error);
    return userMessage;
  }

  /// 获取网络错误严重程度
  ErrorSeverity _getNetworkErrorSeverity(int? statusCode) {
    if (statusCode == null) return ErrorSeverity.high;

    if (statusCode >= 500) return ErrorSeverity.high;
    if (statusCode >= 400) return ErrorSeverity.medium;
    return ErrorSeverity.low;
  }

  /// 生成错误ID
  String _generateErrorId() {
    return 'error_${DateTime.now().millisecondsSinceEpoch}_${hashCode}';
  }
}
