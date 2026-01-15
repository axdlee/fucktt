// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 用户上下文
class UserContext {
  final String id;
  final String? username;
  final String? email;
  final Map<String, dynamic>? extra;

  const UserContext({
    required this.id,
    this.username,
    this.email,
    this.extra,
  });
}

/// 面包屑
class Breadcrumb {
  final String message;
  final BreadcrumbCategory category;
  final BreadcrumbLevel level;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  Breadcrumb({
    required this.message,
    required this.category,
    this.level = BreadcrumbLevel.info,
    DateTime? timestamp,
    this.data,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// 面包屑类别
enum BreadcrumbCategory {
  user,
  http,
  navigation,
  error,
  custom,
}

/// 面包屑级别
enum BreadcrumbLevel {
  debug,
  info,
  warning,
  error,
}

/// Sentry级别
enum SentryLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

/// 错误上报接口
abstract class IErrorReporter {
  /// 获取Sentry DSN
  String get sentryDSN;

  /// 获取环境名称
  String get environment;

  /// 获取标签
  Map<String, String> get tags;

  /// 获取是否启用
  bool get enabled;

  /// 获取采样率
  double get sampleRate;

  /// 设置是否启用
  ///
  /// 参数 [enabled] 是否启用
  void setEnabled(bool enabled);

  /// 设置采样率
  ///
  /// 参数 [rate] 采样率(0.0-1.0)
  /// 抛出 [ArgumentError] 如果rate不在0.0-1.0范围内
  void setSampleRate(double rate);

  /// 上报错误
  ///
  /// 参数 [error] 错误对象, 不能为null
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [context] 上下文信息, 可选
  /// 抛出 [ArgumentError] 如果error为null
  /// 抛出 [ErrorReporterException] 如果上报失败
  void reportError(Object error, StackTrace? stackTrace,
      {Map<String, dynamic>? context});

  /// 上报消息
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [level] 日志级别, 默认INFO
  /// 参数 [context] 上下文信息, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void reportMessage(String message,
      {SentryLevel level = SentryLevel.info, Map<String, dynamic>? context});

  /// 捕获异常
  ///
  /// 参数 [exception] 异常对象, 不能为null
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [context] 上下文信息, 可选
  /// 抛出 [ArgumentError] 如果exception为null
  /// 抛出 [ErrorReporterException] 如果捕获失败
  void captureException(dynamic exception,
      {StackTrace? stackTrace, Map<String, dynamic>? context});

  /// 设置用户上下文
  ///
  /// 参数 [user] 用户上下文, 不能为null
  /// 抛出 [ArgumentError] 如果user为null
  void setUser(UserContext user);

  /// 清除用户上下文
  void clearUser();

  /// 添加面包屑
  ///
  /// 参数 [breadcrumb] 面包屑, 不能为null
  /// 抛出 [ArgumentError] 如果breadcrumb为null
  void addBreadcrumb(Breadcrumb breadcrumb);

  /// 清除面包屑
  void clearBreadcrumbs();

  /// 设置上下文
  ///
  /// 参数 [key] 键, 不能为空
  /// 参数 [value] 值, 不能为null
  /// 抛出 [ArgumentError] 如果key或value为null
  void setContext(String key, Map<String, dynamic> value);

  /// 清除指定上下文
  ///
  /// 参数 [key] 键, 不能为空
  /// 抛出 [ArgumentError] 如果key为空
  void clearContext(String key);

  /// 清除所有上下文
  void clearContexts();
}

/// 错误上报异常
class ErrorReporterException implements Exception {
  final String message;
  final dynamic innerException;

  ErrorReporterException(this.message, [this.innerException]);

  @override
  String toString() => 'ErrorReporterException: $message';
}
