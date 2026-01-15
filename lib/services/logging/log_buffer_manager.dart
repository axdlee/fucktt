// ignore_for_file: prefer_relative_imports
import 'package:value_filter/abstract/i_structured_logger.dart';
import 'log_level_comparator.dart';

/// 日志缓冲区管理器
///
/// 负责管理日志条目的存储、搜索和清理
class LogBufferManager {
  final List<LogEntry> _buffer = [];
  int _entryCount = 0;

  /// 当前缓冲区大小
  int get size => _buffer.length;

  /// 添加日志条目到缓冲区
  void add(LogEntry entry) {
    _buffer.add(entry);
  }

  /// 搜索日志条目
  ///
  /// [filter] 过滤条件
  /// [levelComparator] 日志级别比较器，用于级别过滤
  List<LogEntry> search(LogFilter filter, LogLevelComparator levelComparator) {
    var results = List<LogEntry>.from(_buffer);

    if (filter.minLevel != null) {
      results = results
          .where((log) =>
              levelComparator.shouldLogLevel(filter.minLevel!, log.level))
          .toList();
    }

    if (filter.maxLevel != null) {
      final maxLevel = levelComparator.getNextLevel(filter.maxLevel!);
      results = results
          .where((log) => !levelComparator.shouldLogLevel(maxLevel, log.level))
          .toList();
    }

    if (filter.loggerName != null) {
      results =
          results.where((log) => log.loggerName == filter.loggerName).toList();
    }

    if (filter.start != null) {
      results =
          results.where((log) => log.timestamp.isAfter(filter.start!)).toList();
    }

    if (filter.end != null) {
      results =
          results.where((log) => log.timestamp.isBefore(filter.end!)).toList();
    }

    if (filter.tags != null) {
      results = results.where((log) {
        if (log.tags == null) return false;
        for (final tag in filter.tags!.entries) {
          if (log.tags![tag.key] != tag.value) return false;
        }
        return true;
      }).toList();
    }

    if (filter.messagePattern != null) {
      final pattern = RegExp(filter.messagePattern!);
      results = results.where((log) => pattern.hasMatch(log.message)).toList();
    }

    return results;
  }

  /// 获取所有日志条目
  List<LogEntry> getAll() => List<LogEntry>.from(_buffer);

  /// 获取指定数量的最新日志条目
  List<LogEntry> getLatest(int count) {
    final startIndex = _buffer.length > count ? _buffer.length - count : 0;
    return _buffer.sublist(startIndex);
  }

  /// 清空缓冲区
  ///
  /// [before] 只清空指定时间之前的日志，如果为null则清空全部
  /// 返回清除的条目数量
  int clear({DateTime? before}) {
    if (before == null) {
      final count = _buffer.length;
      _buffer.clear();
      return count;
    }

    final initialCount = _buffer.length;
    _buffer.removeWhere((log) => log.timestamp.isBefore(before));
    return initialCount - _buffer.length;
  }

  /// 生成唯一ID
  String generateId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${_entryCount++}';
  }
}
