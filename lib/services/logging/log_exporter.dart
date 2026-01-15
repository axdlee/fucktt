// ignore_for_file: prefer_const_declarations
import 'dart:developer' as developer;
import '../../abstract/i_structured_logger.dart';

/// 日志导出器
class LogExporter {
  /// 导出日志到文件
  static Future<void> export(
    List<LogEntry> logs,
    String outputPath, {
    LogExportFormat? format,
  }) async {
    final useFormat = format ?? LogExportFormat.json;
    final content = useFormat == LogExportFormat.json
        ? _exportAsJson(logs)
        : useFormat == LogExportFormat.csv
            ? _exportAsCsv(logs)
            : _exportAsText(logs);

    // TODO: Implement actual file writing
    developer.log(
        'Exporting ${logs.length} log entries to $outputPath as ${useFormat.name}',
        name: 'StructuredLogger');
    developer.log(
        'Content: ${content.substring(0, content.length > 100 ? 100 : content.length)}...',
        name: 'StructuredLogger');
  }

  static String _exportAsJson(List<LogEntry> logs) {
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

  static String _exportAsCsv(List<LogEntry> logs) {
    final headers = 'id,timestamp,level,message,loggerName,tags\n';
    final rows = logs.map((e) =>
        '${e.id},${e.timestamp.toIso8601String()},${e.level.name},"${e.message}",${e.loggerName},"${e.tags?.toString() ?? ''}"\n');
    return headers + rows.join('');
  }

  static String _exportAsText(List<LogEntry> logs) {
    return logs.map((e) {
      final tagsStr = e.tags != null ? ' [${e.tags!.values.join(',')}]' : '';
      return '[${e.timestamp}] [${e.level.name}] [${e.loggerName}]$tagsStr ${e.message}';
    }).join('\n');
  }
}
