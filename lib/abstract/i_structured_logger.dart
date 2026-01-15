// ignore_for_file: comment_references, dangling_library_doc_comments
/// 日志级别
enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

/// 日志格式
enum LogFormat {
  text,
  json,
  pretty,
}

/// 日志输出目标
enum LogOutput {
  console,
  file,
  remote,
  database,
}

/// 日志条目
class LogEntry {
  final String id;
  final DateTime timestamp;
  final LogLevel level;
  final String message;
  final String? loggerName;
  final Map<String, dynamic>? context;
  final StackTrace? stackTrace;
  final Map<String, String>? tags;

  const LogEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.message,
    this.loggerName,
    this.context,
    this.stackTrace,
    this.tags,
  });
}

/// 日志过滤器
class LogFilter {
  final LogLevel? minLevel;
  final LogLevel? maxLevel;
  final String? loggerName;
  final DateTime? start;
  final DateTime? end;
  final Map<String, String>? tags;
  final String? messagePattern;

  const LogFilter({
    this.minLevel,
    this.maxLevel,
    this.loggerName,
    this.start,
    this.end,
    this.tags,
    this.messagePattern,
  });
}

/// 日志导出格式
enum LogExportFormat {
  json,
  csv,
  text,
}

/// 结构化日志接口
abstract class IStructuredLogger {
  /// 获取最小日志级别
  LogLevel get minLevel;

  /// 获取日志格式
  LogFormat get format;

  /// 获取是否启用远程上报
  bool get enableRemote;

  /// 获取缓冲区大小
  int get bufferSize;

  /// 设置最小日志级别
  ///
  /// 参数 [level] 日志级别, 不能为null
  /// 抛出 [ArgumentError] 如果level为null
  void setLevel(LogLevel level);

  /// 设置日志格式
  ///
  /// 参数 [format] 日志格式, 不能为null
  /// 抛出 [ArgumentError] 如果format为null
  void setFormat(LogFormat format);

  /// 设置是否启用远程上报
  ///
  /// 参数 [enabled] 是否启用
  void setRemoteEnabled(bool enabled);

  /// 记录调试日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void debug(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags});

  /// 记录信息日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void info(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags});

  /// 记录警告日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void warn(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags});

  /// 记录错误日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 参数 [error] 错误对象, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void error(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags,
      Object? error});

  /// 记录致命错误日志
  ///
  /// 参数 [message] 消息, 不能为空
  /// 参数 [context] 上下文, 可选
  /// 参数 [stackTrace] 堆栈跟踪, 可选
  /// 参数 [tags] 标签, 可选
  /// 参数 [error] 错误对象, 可选
  /// 抛出 [ArgumentError] 如果message为空
  void fatal(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags,
      Object? error});

  /// 搜索日志
  ///
  /// 参数 [filter] 过滤器, 不能为null
  /// 返回 [List<LogEntry>] 日志条目列表
  /// 抛出 [ArgumentError] 如果filter为null
  List<LogEntry> search(LogFilter filter);

  /// 清空日志
  ///
  /// 参数 [before] 清除指定时间之前的日志, 可选
  /// 返回 [int] 清除的日志条目数
  int clear({DateTime? before});

  /// 获取日志条目数量
  ///
  /// 参数 [filter] 过滤器, 可选
  /// 返回 [int] 日志条目数量
  int getCount({LogFilter? filter});

  /// 导出日志
  ///
  /// 参数 [outputPath] 输出路径, 不能为空
  /// 参数 [format] 导出格式, 默认JSON
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果outputPath为空
  /// 抛出 [FileSystemException] 如果导出失败
  Future<void> exportLog(String outputPath, {LogExportFormat? format});
}
