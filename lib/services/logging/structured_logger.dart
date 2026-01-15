// ignore_for_file: prefer_final_fields, prefer_final_locals
// ignore_for_file: prefer_relative_imports
import 'package:logging/logging.dart';
import 'package:value_filter/abstract/i_structured_logger.dart';
import 'package:value_filter/abstract/i_error_reporter.dart';
import 'log_buffer_manager.dart';
import 'log_level_comparator.dart';
import 'log_formatter.dart';
import 'log_output_handler.dart';

/// 结构化日志记录器
///
/// 提供结构化日志记录、错误报告集成和敏感数据脱敏
class StructuredLogger implements IStructuredLogger {
  final _logger = Logger('StructuredLogger');
  final LogBufferManager _bufferManager;
  final LogLevelComparator _levelComparator;
  final LogFormatter _formatter;
  final LogOutputHandler _outputHandler;
  final IErrorReporter? _errorReporter;

  String _loggerName;
  LogLevel _minLevel;
  LogFormat _format;
  bool _enableRemote;

  // 敏感数据字段列表（将在这些字段上应用脱敏）
  static const _sensitiveContextKeys = {
    'apiKey',
    'token',
    'password',
    'secret',
    'creditCard',
    'email',
    'phone',
    'address',
  };

  StructuredLogger({
    LogLevel minLevel = LogLevel.debug,
    LogFormat format = LogFormat.json,
    bool enableRemote = true,
    IErrorReporter? errorReporter,
    String? loggerName,
  })  : _bufferManager = LogBufferManager(),
        _levelComparator = LogLevelComparator(),
        _formatter = LogFormatter(),
        _outputHandler = LogOutputHandler(loggerName: loggerName),
        _errorReporter = errorReporter,
        _loggerName = loggerName ?? 'StructuredLogger',
        _minLevel = minLevel,
        _format = format,
        _enableRemote = enableRemote;

  @override
  LogLevel get minLevel => _minLevel;

  @override
  LogFormat get format => _format;

  @override
  bool get enableRemote => _enableRemote;

  @override
  int get bufferSize => _bufferManager.size;

  @override
  void setLevel(LogLevel level) {
    _minLevel = level;
  }

  @override
  void setFormat(LogFormat format) {
    _format = format;
  }

  @override
  void setRemoteEnabled(bool enabled) {
    _enableRemote = enabled;
  }

  @override
  void debug(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags}) {
    _log(LogLevel.debug, message,
        context: context, stackTrace: stackTrace, tags: tags);
  }

  @override
  void info(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags}) {
    _log(LogLevel.info, message,
        context: context, stackTrace: stackTrace, tags: tags);
  }

  @override
  void warn(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags}) {
    _log(LogLevel.warning, message,
        context: context, stackTrace: stackTrace, tags: tags);
  }

  @override
  void error(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags,
      Object? error}) {
    _log(LogLevel.error, message,
        context: context, stackTrace: stackTrace, tags: tags, error: error);
  }

  @override
  void fatal(String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags,
      Object? error}) {
    _log(LogLevel.fatal, message,
        context: context, stackTrace: stackTrace, tags: tags, error: error);
  }

  void _log(LogLevel level, String message,
      {Map<String, dynamic>? context,
      StackTrace? stackTrace,
      Map<String, String>? tags,
      Object? error}) {
    if (_levelComparator.shouldLogLevel(_minLevel, level)) {
      // 脱敏敏感数据
      final maskedMessage = _maskSensitiveData(message);
      final maskedContext = _maskSensitiveContext(context);

      final entry = LogEntry(
        id: _bufferManager.generateId(),
        timestamp: DateTime.now(),
        level: level,
        message: maskedMessage,
        loggerName: _loggerName,
        context: maskedContext,
        stackTrace: stackTrace,
        tags: tags,
      );

      _bufferManager.add(entry);
      _outputHandler.output(entry, error: error);

      // 将错误/致命级别的日志发送到错误报告器
      if (SentryLevelMapper.shouldSendToSentry(level, _enableRemote, error)) {
        _errorReporter?.captureException(
          error!,
          stackTrace: stackTrace,
          context: maskedContext,
        );
      }
    }
  }

  /// 脱敏消息中的敏感数据
  String _maskSensitiveData(String message) {
    var masked = message;

    // 脱敏API密钥（格式：sk-开头，后接任意字符）
    masked = masked.replaceAllMapped(RegExp(r'\bsk-[a-zA-Z0-9_-]{20,}'),
        (match) => '${match.group(0)!.substring(0, 3)}...');

    // 脱敏Bearer token
    masked = masked.replaceAllMapped(
        RegExp(r'\bBearer [a-zA-Z0-9\.-_=+/]{10,}'),
        (match) => '${match.group(0)!.substring(0, 6)}...');

    // 脱敏邮箱
    masked = masked.replaceAllMapped(RegExp(r'\b[\w\.-]+@[\w\.-]+\.\w{2,}\b'),
        (match) {
      final parts = match.group(0)!.split('@');
      if (parts[0].length <= 2) {
        return '****@${parts[1]}';
      }
      final username = parts[0].substring(0, 2);
      final stars = '*' * (parts[0].length - 2);
      return '$username$stars@${parts[1]}';
    });

    // 脱敏电话号码
    masked = masked.replaceAllMapped(RegExp(r'\b\d{3}[-.]?\d{3}[-.]?\d{4}\b'),
        (match) => '***-***-${match.group(0)!.substring(-4)}');

    // 脱敏身份证号（简化模式）
    masked = masked.replaceAllMapped(RegExp(r'\b\d{17}[\dXx]\b'),
        (match) => '${match.group(0)!.substring(0, 6)}********');

    return masked;
  }

  /// 脱敏上下文中的敏感字段
  Map<String, dynamic>? _maskSensitiveContext(Map<String, dynamic>? context) {
    if (context == null) return context;

    final maskedContext = <String, dynamic>{};

    for (final entry in context.entries) {
      final key = entry.key;
      final value = entry.value;

      // 检查是否是敏感字段
      if (_sensitiveContextKeys.contains(key.toLowerCase())) {
        // 字符串脱敏
        if (value is String) {
          maskedContext[key] = _maskSensitiveData(value);
        }
        // Map脱敏（递归处理嵌套的敏感字段）
        else if (value is Map) {
          maskedContext[key] =
              _maskSensitiveContext(value as Map<String, dynamic>);
        } else {
          maskedContext[key] = value; // 非敏感类型保持原样
        }
      } else {
        maskedContext[key] = value;
      }
    }

    return maskedContext;
  }

  @override
  List<LogEntry> search(LogFilter filter) {
    return _bufferManager.search(filter, _levelComparator);
  }

  @override
  int clear({DateTime? before}) {
    return _bufferManager.clear(before: before);
  }

  @override
  int getCount({LogFilter? filter}) {
    if (filter == null) {
      return _bufferManager.size;
    }
    return search(filter).length;
  }

  @override
  Future<void> exportLog(String outputPath, {LogExportFormat? format}) async {
    final useFormat = format ?? LogExportFormat.json;
    final logs = _bufferManager.getAll();
    final content = _formatter.export(logs, format: useFormat);

    // TODO: 实现实际文件写入
    _logger.info(
        'Exporting ${logs.length} log entries to $outputPath as ${useFormat.name}');
    _logger.info(
        'Content: ${content.length > 100 ? content.substring(0, 100) : content}...');
  }
}
