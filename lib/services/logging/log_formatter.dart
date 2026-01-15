// ignore_for_file: prefer_relative_imports
// ignore_for_file: prefer_const_declarations
// ignore_for_file: unnecessary_brace_in_string_interps
import 'package:value_filter/abstract/i_structured_logger.dart';

/// 日志格式化器
///
/// 负责将日志条目格式化为不同导出格式
class LogFormatter {
  /// 将日志条目导出为JSON格式
  String exportAsJson(List<LogEntry> logs) {
    final entries = logs
        .map((e) => {
              'id': e.id,
              'timestamp': e.timestamp.toIso8601String(),
              'level': e.level.name,
              'message': e.message,
              'loggerName': e.loggerName,
              'context': e.context,
              'tags': e.tags,
            })
        .toList();

    return entries.toString();
  }

  /// 将日志条目导出为CSV格式
  String exportAsCsv(List<LogEntry> logs) {
    final headers = 'id,timestamp,level,message,loggerName,tags\n';
    final rows = logs.map((e) =>
        '${e.id},${e.timestamp.toIso8601String()},${e.level.name},"${e.message}",${e.loggerName},"${e.tags?.toString() ?? ''}"\n');
    return headers + rows.join('');
  }

  /// 将日志条目导出为文本格式
  String exportAsText(List<LogEntry> logs) {
    return logs.map((e) {
      final tagsStr = e.tags != null ? ' [${e.tags!.values.join(',')}]' : '';
      return '[${e.timestamp}] [${e.level.name}] [${e.loggerName}]$tagsStr ${e.message}';
    }).join('\n');
  }

  /// 根据指定格式导出日志
  ///
  /// [logs] 要导出的日志条目列表
  /// [format] 导出格式，默认为JSON
  String export(List<LogEntry> logs,
      {LogExportFormat format = LogExportFormat.json}) {
    switch (format) {
      case LogExportFormat.json:
        return exportAsJson(logs);
      case LogExportFormat.csv:
        return exportAsCsv(logs);
      case LogExportFormat.text:
        return exportAsText(logs);
    }
  }

  /// 格式化单个日志条目用于控制台输出
  ///
  /// [entry] 日志条目
  /// [error] 可选的错误对象
  String formatForConsole(LogEntry entry, {Object? error}) {
    final levelTag = entry.level.name.toUpperCase();
    final loggerName = entry.loggerName ?? 'Unknown';
    final errorStr = error != null ? ' Error: $error' : '';
    return '[$levelTag] [$loggerName] ${entry.message}$errorStr';
  }

  /// 格式化单个日志条目用于文件输出
  ///
  /// [entry] 日志条目
  String formatForFile(LogEntry entry) {
    final timestamp = entry.timestamp.toIso8601String();
    final level = entry.level.name.toUpperCase();
    final loggerName = entry.loggerName ?? 'Unknown';
    final tagsStr = entry.tags != null ? ' Tags: ${entry.tags}' : '';
    final contextStr =
        entry.context != null ? ' Context: ${entry.context}' : '';
    return '[$timestamp] [$level] [$loggerName]${tagsStr}${contextStr} ${entry.message}';
  }
}
