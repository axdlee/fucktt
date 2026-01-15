// ignore_for_file: prefer_relative_imports
import 'package:value_filter/abstract/i_structured_logger.dart';
import 'log_formatter.dart';
import 'dart:developer' as developer;
import 'package:sentry_flutter/sentry_flutter.dart' as sentry;

/// 日志输出处理器
///
/// 负责将日志条目输出到不同目标（控制台、文件、远程、数据库）
class LogOutputHandler {
  final LogFormatter _formatter;
  final Set<LogOutput> _enabledOutputs;
  final String? _loggerName;

  LogOutputHandler({
    Set<LogOutput> enabledOutputs = const {LogOutput.console},
    String? loggerName,
  })  : _enabledOutputs = enabledOutputs,
        _loggerName = loggerName,
        _formatter = LogFormatter();

  /// 输出日志条目到所有启用的目标
  ///
  /// [entry] 日志条目
  /// [error] 可选的错误对象
  void output(LogEntry entry, {Object? error}) {
    if (_enabledOutputs.contains(LogOutput.console)) {
      _outputToConsole(entry, error: error);
    }
    if (_enabledOutputs.contains(LogOutput.file)) {
      // TODO: 实现文件输出
    }
    if (_enabledOutputs.contains(LogOutput.remote)) {
      // 远程日志由错误报告器处理
    }
    if (_enabledOutputs.contains(LogOutput.database)) {
      // TODO: 实现数据库输出
    }
  }

  /// 输出日志到控制台
  void _outputToConsole(LogEntry entry, {Object? error}) {
    final message = _formatter.formatForConsole(entry, error: error);
    developer.log(
      message,
      name: entry.loggerName ?? _loggerName ?? 'StructuredLogger',
      error: error,
    );
  }

  /// 启用指定的输出目标
  void enableOutput(LogOutput output) {
    _enabledOutputs.add(output);
  }

  /// 禁用指定的输出目标
  void disableOutput(LogOutput output) {
    _enabledOutputs.remove(output);
  }

  /// 检查指定的输出目标是否已启用
  bool isOutputEnabled(LogOutput output) {
    return _enabledOutputs.contains(output);
  }

  /// 获取所有启用的输出目标
  Set<LogOutput> getEnabledOutputs() {
    return Set<LogOutput>.from(_enabledOutputs);
  }
}

/// Sentry集成器
///
/// 负责将日志级别映射到Sentry级别
class SentryLevelMapper {
  /// 将自定义日志级别映射到Sentry级别
  static sentry.SentryLevel mapToSentryLevel(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return sentry.SentryLevel.debug;
      case LogLevel.info:
        return sentry.SentryLevel.info;
      case LogLevel.warning:
        return sentry.SentryLevel.warning;
      case LogLevel.error:
        return sentry.SentryLevel.error;
      case LogLevel.fatal:
        return sentry.SentryLevel.fatal;
    }
  }

  /// 判断是否应该将日志发送到Sentry
  ///
  /// [level] 日志级别
  /// [enableRemote] 是否启用远程日志
  /// [error] 错误对象（必需）
  static bool shouldSendToSentry(
    LogLevel level,
    bool enableRemote,
    Object? error,
  ) {
    return (level == LogLevel.error || level == LogLevel.fatal) &&
        enableRemote &&
        error != null;
  }
}
