// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// T112 [US3]: MockStructuredLogger
// 用途：为测试提供可控的StructuredLogger模拟对象

import '../../lib/abstract/i_structured_logger.dart';

/// MockStructuredLogger - 用于测试的结构化日志模拟
class MockStructuredLogger implements IStructuredLogger {
  LogLevel _minLevel = LogLevel.debug;
  LogFormat _format = LogFormat.text;
  bool _enableRemote = false;
  final int _bufferSize = 1000;

  final List<LogEntry> _logs = [];

  // 可配置的行为
  bool shouldThrowOnExport = false;
  Exception? exportException;

  MockStructuredLogger({
    LogLevel? minLevel,
    LogFormat? format,
    bool? enableRemote,
  }) {
    if (minLevel != null) _minLevel = minLevel;
    if (format != null) _format = format;
    if (enableRemote != null) _enableRemote = enableRemote;
  }

  @override
  LogLevel get minLevel => _minLevel;

  @override
  LogFormat get format => _format;

  @override
  bool get enableRemote => _enableRemote;

  @override
  int get bufferSize => _bufferSize;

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
  void debug(
    String message, {
    Map<String, dynamic>? context,
    StackTrace? stackTrace,
    Map<String, String>? tags,
  }) {
    _log(LogLevel.debug, message, context, stackTrace, tags);
  }

  @override
  void info(
    String message, {
    Map<String, dynamic>? context,
    StackTrace? stackTrace,
    Map<String, String>? tags,
  }) {
    _log(LogLevel.info, message, context, stackTrace, tags);
  }

  @override
  void warn(
    String message, {
    Map<String, dynamic>? context,
    StackTrace? stackTrace,
    Map<String, String>? tags,
  }) {
    _log(LogLevel.warning, message, context, stackTrace, tags);
  }

  @override
  void error(
    String message, {
    Map<String, dynamic>? context,
    StackTrace? stackTrace,
    Map<String, String>? tags,
    Object? error,
  }) {
    final enhancedContext = Map<String, dynamic>.from(context ?? {});
    if (error != null) {
      enhancedContext['error'] = error.toString();
    }
    _log(LogLevel.error, message, enhancedContext, stackTrace, tags);
  }

  @override
  void fatal(
    String message, {
    Map<String, dynamic>? context,
    StackTrace? stackTrace,
    Map<String, String>? tags,
    Object? error,
  }) {
    final enhancedContext = Map<String, dynamic>.from(context ?? {});
    if (error != null) {
      enhancedContext['error'] = error.toString();
    }
    _log(LogLevel.fatal, message, enhancedContext, stackTrace, tags);
  }

  void _log(
    LogLevel level,
    String message,
    Map<String, dynamic>? context,
    StackTrace? stackTrace,
    Map<String, String>? tags,
  ) {
    if (message.isEmpty) {
      throw ArgumentError('Message cannot be empty');
    }

    // 检查日志级别
    if (level.index < _minLevel.index) {
      return;
    }

    final entry = LogEntry(
      id: 'log-${_logs.length + 1}',
      timestamp: DateTime.now(),
      level: level,
      message: message,
      loggerName: 'MockStructuredLogger',
      context: context,
      stackTrace: stackTrace,
      tags: tags,
    );

    _logs.add(entry);

    // 检查缓冲区大小
    if (_logs.length > _bufferSize) {
      _logs.removeAt(0);
    }
  }

  @override
  List<LogEntry> search(LogFilter filter) {
    return _logs.where((entry) {
      // 检查级别范围
      if (filter.minLevel != null &&
          entry.level.index < filter.minLevel!.index) {
        return false;
      }
      if (filter.maxLevel != null &&
          entry.level.index > filter.maxLevel!.index) {
        return false;
      }

      // 检查logger名称
      if (filter.loggerName != null && entry.loggerName != filter.loggerName) {
        return false;
      }

      // 检查时间范围
      if (filter.start != null && entry.timestamp.isBefore(filter.start!)) {
        return false;
      }
      if (filter.end != null && entry.timestamp.isAfter(filter.end!)) {
        return false;
      }

      // 检查标签
      if (filter.tags != null) {
        if (entry.tags == null) return false;
        for (final tag in filter.tags!.entries) {
          if (entry.tags![tag.key] != tag.value) {
            return false;
          }
        }
      }

      // 检查消息模式
      if (filter.messagePattern != null) {
        final regex = RegExp(filter.messagePattern!);
        if (!regex.hasMatch(entry.message)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  int clear({DateTime? before}) {
    if (before == null) {
      final count = _logs.length;
      _logs.clear();
      return count;
    }

    final toRemove =
        _logs.where((entry) => entry.timestamp.isBefore(before)).toList();
    final count = toRemove.length;
    _logs.removeWhere((entry) => entry.timestamp.isBefore(before));
    return count;
  }

  @override
  int getCount({LogFilter? filter}) {
    if (filter == null) {
      return _logs.length;
    }
    return search(filter).length;
  }

  @override
  Future<void> exportLog(String outputPath, {LogExportFormat? format}) async {
    if (outputPath.isEmpty) {
      throw ArgumentError('Output path cannot be empty');
    }

    if (shouldThrowOnExport) {
      throw exportException ?? Exception('Mock export error');
    }

    // 模拟导出延迟
    await Future.delayed(const Duration(milliseconds: 100));
  }

  // 测试辅助方法

  /// 重置日志器
  void reset() {
    _logs.clear();
    _minLevel = LogLevel.debug;
    _format = LogFormat.text;
    _enableRemote = false;
    shouldThrowOnExport = false;
    exportException = null;
  }

  /// 获取所有日志
  List<LogEntry> getAllLogs() => List.unmodifiable(_logs);

  /// 获取指定级别的日志数量
  int getCountByLevel(LogLevel level) {
    return _logs.where((entry) => entry.level == level).length;
  }

  /// 获取最后N条日志
  List<LogEntry> getLastNLogs(int n) {
    if (n <= 0) return [];
    if (n >= _logs.length) return List.from(_logs);
    return _logs.sublist(_logs.length - n);
  }

  /// 检查是否包含特定消息
  bool containsMessage(String message) {
    return _logs.any((entry) => entry.message.contains(message));
  }

  /// 检查是否包含特定级别和消息
  bool containsLogWithLevelAndMessage(LogLevel level, String message) {
    return _logs.any(
      (entry) => entry.level == level && entry.message.contains(message),
    );
  }

  /// 获取错误日志数量（error + fatal）
  int getErrorCount() {
    return _logs
        .where((entry) =>
            entry.level == LogLevel.error || entry.level == LogLevel.fatal)
        .length;
  }

  /// 获取最后一条日志
  LogEntry? getLastLog() {
    if (_logs.isEmpty) return null;
    return _logs.last;
  }
}
