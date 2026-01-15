// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 错误类型枚举
enum ErrorType {
  network,
  storage,
  ai,
  validation,
  permission,
  system,
  unknown,
}

/// 错误严重级别
enum ErrorSeverity {
  low,
  medium,
  high,
  critical,
}

/// 应用错误模型
class AppError {
  final String id;
  final ErrorType type;
  final ErrorSeverity severity;
  final String message;
  final String? details;
  final StackTrace? stackTrace;
  final DateTime timestamp;
  final Map<String, dynamic> context;

  AppError({
    required this.id,
    required this.type,
    required this.severity,
    required this.message,
    this.details,
    this.stackTrace,
    DateTime? timestamp,
    this.context = const {},
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'severity': severity.name,
      'message': message,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
      'context': context,
      'stackTrace': stackTrace?.toString(),
    };
  }

  factory AppError.fromJson(Map<String, dynamic> json) {
    return AppError(
      id: json['id'],
      type: ErrorType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ErrorType.unknown,
      ),
      severity: ErrorSeverity.values.firstWhere(
        (e) => e.name == json['severity'],
        orElse: () => ErrorSeverity.medium,
      ),
      message: json['message'],
      details: json['details'],
      timestamp: DateTime.parse(json['timestamp']),
      context: Map<String, dynamic>.from(json['context'] ?? {}),
    );
  }

  /// 获取友好的错误消息
  String getUserMessage() {
    switch (type) {
      case ErrorType.network:
        return '网络连接失败，请检查网络设置';
      case ErrorType.storage:
        return '数据存储失败';
      case ErrorType.ai:
        return 'AI服务异常，请稍后重试';
      case ErrorType.validation:
        return '输入数据格式错误';
      case ErrorType.permission:
        return '权限不足';
      case ErrorType.system:
        return '系统错误';
      case ErrorType.unknown:
        return '未知错误';
    }
  }

  /// 检查是否为关键错误
  bool get isCritical => severity == ErrorSeverity.critical;

  /// 检查是否为高级错误
  bool get isHighSeverity => severity == ErrorSeverity.high || isCritical;
}
