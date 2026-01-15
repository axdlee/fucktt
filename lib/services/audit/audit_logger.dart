// ignore_for_file: prefer_relative_imports
// ignore_for_file: prefer_final_locals
// ignore_for_file: curly_braces_in_flow_control_structures
import 'package:value_filter/abstract/i_audit_logger.dart';
import 'package:value_filter/models/audit_event_model.dart';
import 'package:value_filter/services/storage/box_initializer.dart';
import 'package:hive/hive.dart';
import 'dart:async';

/// 审计日志记录器
///
/// 提供安全事件记录和查询功能，使用Hive持久化
class AuditLogger implements IAuditLogger {
  final _storagePath = 'audit_log.json';
  final _maxSize = 10000;
  final _retentionDays = 90;

  late Box<AuditEventModel> _eventBox;
  bool _isInitialized = false;

  @override
  String get storagePath => _storagePath;

  @override
  int get maxSize => _maxSize;

  @override
  int get retentionDays => _retentionDays;

  /// 初始化审计日志器
  Future<void> initialize() async {
    if (_isInitialized) return;

    _eventBox = await BoxInitializer.auditEventBox;
    _isInitialized = true;
  }

  /// 确保已初始化
  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError('AuditLogger not initialized. Call initialize() first.');
    }
  }

  @override
  Future<void> logEvent(AuditEvent event) async {
    _ensureInitialized();

    final eventModel = AuditEventModel.fromAuditEvent(event);

    // 检查是否超过最大容量
    if (_eventBox.length >= _maxSize) {
      throw AuditLogFullException('AUDIT_LOG_FULL: Audit log is full');
    }

    await _eventBox.put(eventModel.id, eventModel);

    // 自动清理过期日志
    await _cleanupOldLogs();
  }

  @override
  Future<void> logEventBatch(List<AuditEvent> events) async {
    _ensureInitialized();

    if (events.isEmpty) {
      throw ArgumentError('AUDIT_INVALID_EVENT: Events cannot be empty');
    }

    for (final event in events) {
      await logEvent(event);
    }
  }

  @override
  Future<List<AuditEvent>> getEvents({
    DateTime? start,
    DateTime? end,
    String? eventType,
    String? userId,
    int limit = 100,
    int offset = 0,
  }) async {
    _ensureInitialized();

    final allEvents = _eventBox.values.toList();

    var filtered = allEvents.where((event) {
      if (start != null && event.timestamp.isBefore(start)) {
        return false;
      }
      if (end != null && event.timestamp.isAfter(end)) {
        return false;
      }
      if (eventType != null && event.eventType != eventType) {
        return false;
      }
      if (userId != null && event.userId != userId) {
        return false;
      }
      return true;
    }).toList();

    // 转换为接口类型
    final result = filtered.map((e) => e.toAuditEvent()).toList();

    // 排序（倒序）
    result.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    // 分页
    return result.skip(offset).take(limit).toList();
  }

  @override
  Future<List<AuditEvent>> searchEvents(String query) async {
    _ensureInitialized();

    if (query.isEmpty) {
      throw ArgumentError('AUDIT_INVALID_QUERY: Query cannot be empty');
    }

    final pattern = RegExp(query, caseSensitive: false);

    final allEvents = _eventBox.values.toList();

    return allEvents
        .where((event) {
          if (pattern.hasMatch(event.id)) return true;
          if (pattern.hasMatch(event.eventType)) return true;
          if (pattern.hasMatch(event.userId)) return true;
          if (pattern.hasMatch(event.action)) return true;
          if (event.resource != null && pattern.hasMatch(event.resource!))
            return true;
          if (event.context != null) {
            final contextStr = event.context.toString();
            if (pattern.hasMatch(contextStr)) return true;
          }
          return false;
        })
        .map((e) => e.toAuditEvent())
        .toList();
  }

  @override
  Future<void> exportLog(String outputPath, {ExportFormat? format}) async {
    _ensureInitialized();

    if (outputPath.isEmpty) {
      throw ArgumentError('AUDIT_EXPORT_FAILED: Output path cannot be empty');
    }

    final useFormat = format ?? ExportFormat.json;
    final allEvents = _eventBox.values.toList();

    switch (useFormat) {
      case ExportFormat.json:
        // TODO: 实现实际文件写入
        allEvents.map((e) => e.toAuditEvent().toJson()).toList();
        break;

      case ExportFormat.csv:
        [
          [
            'id',
            'timestamp',
            'eventType',
            'userId',
            'action',
            'resource',
            'status'
          ],
          ...allEvents.map((e) => [
                e.id,
                e.timestamp.toIso8601String(),
                e.eventType,
                e.userId,
                e.action,
                e.resource ?? '',
                e.status.name,
              ])
        ];
        // TODO: 实现实际文件写入
        break;

      case ExportFormat.xml:
        // TODO: 实现XML导出
        break;
    }
  }

  @override
  Future<void> clearLog({DateTime? before}) async {
    _ensureInitialized();

    if (before != null) {
      final keysToDelete = <String>[];
      for (final event in _eventBox.values) {
        if (event.timestamp.isBefore(before)) {
          keysToDelete.add(event.id);
        }
      }
      for (final key in keysToDelete) {
        await _eventBox.delete(key);
      }
    } else {
      await _eventBox.clear();
    }
  }

  /// 清理过期日志（基于保留周期）
  Future<void> _cleanupOldLogs() async {
    final cutoff = DateTime.now().subtract(Duration(days: _retentionDays));
    await clearLog(before: cutoff);
  }

  @override
  AuditStats getStats({DateTimeRange? range}) {
    _ensureInitialized();

    final allEvents = _eventBox.values.toList();

    var filtered = range != null
        ? allEvents.where((e) =>
            e.timestamp.isAfter(range.start) && e.timestamp.isBefore(range.end))
        : allEvents;

    final totalEvents = filtered.length;
    final eventsByType = <String, int>{};
    final eventsByUser = <String, int>{};
    var successCount = 0;
    var failureCount = 0;

    for (final event in filtered) {
      eventsByType[event.eventType] = (eventsByType[event.eventType] ?? 0) + 1;
      eventsByUser[event.userId] = (eventsByUser[event.userId] ?? 0) + 1;

      if (event.status == AuditEventStatusModel.success) {
        successCount++;
      } else if (event.status == AuditEventStatusModel.failure) {
        failureCount++;
      }
    }

    DateTimeRange timeRange;
    if (range != null) {
      timeRange = range;
    } else if (filtered.isNotEmpty) {
      timeRange = DateTimeRange(
        start: filtered.first.timestamp,
        end: filtered.last.timestamp,
      );
    } else {
      timeRange = DateTimeRange(
        start: DateTime.now(),
        end: DateTime.now(),
      );
    }

    return AuditStats(
      totalEvents: totalEvents,
      eventsByType: eventsByType,
      eventsByUser: eventsByUser,
      successCount: successCount,
      failureCount: failureCount,
      timeRange: timeRange,
    );
  }

  @override
  Future<int> getCount({String? eventType}) async {
    _ensureInitialized();

    if (eventType != null) {
      return _eventBox.values.where((e) => e.eventType == eventType).length;
    }
    return _eventBox.length;
  }

  /// 关闭审计日志器
  Future<void> close() async {
    await _eventBox.close();
    _isInitialized = false;
  }
}
