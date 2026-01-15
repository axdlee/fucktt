// ignore_for_file: comment_references, dangling_library_doc_comments
/// 审计事件
class AuditEvent {
  final String id;
  final DateTime timestamp;
  final String eventType;
  final String userId;
  final String action;
  final String? resource;
  final Map<String, dynamic>? context;
  final AuditEventStatus status;
  final String? errorMessage;

  const AuditEvent({
    required this.id,
    required this.timestamp,
    required this.eventType,
    required this.userId,
    required this.action,
    this.resource,
    this.context,
    required this.status,
    this.errorMessage,
  });

  /// 转换为JSON（用于导出）
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'eventType': eventType,
      'userId': userId,
      'action': action,
      'resource': resource,
      'context': context,
      'status': status.name,
      'errorMessage': errorMessage,
    };
  }
}

/// 事件状态
enum AuditEventStatus {
  success,
  failure,
  pending,
}

/// 统计信息
class AuditStats {
  final int totalEvents;
  final Map<String, int> eventsByType;
  final Map<String, int> eventsByUser;
  final int successCount;
  final int failureCount;
  final DateTimeRange timeRange;

  const AuditStats({
    required this.totalEvents,
    required this.eventsByType,
    required this.eventsByUser,
    required this.successCount,
    required this.failureCount,
    required this.timeRange,
  });
}

/// 导出格式
enum ExportFormat {
  json,
  csv,
  xml,
}

/// 时间范围
class DateTimeRange {
  final DateTime start;
  final DateTime end;

  const DateTimeRange({required this.start, required this.end});
}

/// 审计日志接口
abstract class IAuditLogger {
  /// 获取存储路径
  String get storagePath;

  /// 获取最大事件数量
  int get maxSize;

  /// 获取保留天数
  int get retentionDays;

  /// 记录事件
  ///
  /// 参数 [event] 审计事件, 不能为null
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果event为null
  /// 抛出 [AuditLogFullException] 如果日志已满
  Future<void> logEvent(AuditEvent event);

  /// 批量记录事件
  ///
  /// 参数 [events] 审计事件列表, 不能为空
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果events为空
  /// 抛出 [AuditLogFullException] 如果日志已满
  Future<void> logEventBatch(List<AuditEvent> events);

  /// 获取事件列表
  ///
  /// 参数 [start] 开始时间, 可选
  /// 参数 [end] 结束时间, 可选
  /// 参数 [eventType] 事件类型, 可选
  /// 参数 [userId] 用户ID, 可选
  /// 参数 [limit] 限制数量, 默认100
  /// 参数 [offset] 偏移量, 默认0
  /// 返回 [Future<List<AuditEvent>>] 事件列表
  Future<List<AuditEvent>> getEvents({
    DateTime? start,
    DateTime? end,
    String? eventType,
    String? userId,
    int limit = 100,
    int offset = 0,
  });

  /// 搜索事件
  ///
  /// 参数 [query] 搜索查询, 不能为空
  /// 返回 [Future<List<AuditEvent>>] 匹配的事件列表
  /// 抛出 [ArgumentError] 如果query为空
  Future<List<AuditEvent>> searchEvents(String query);

  /// 导出日志
  ///
  /// 参数 [outputPath] 输出路径, 不能为空
  /// 参数 [format] 导出格式, 默认JSON
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果outputPath为空
  /// 抛出 [FileSystemException] 如果导出失败
  Future<void> exportLog(String outputPath, {ExportFormat? format});

  /// 清空日志
  ///
  /// 参数 [before] 清除指定时间之前的事件, 可选
  /// 返回 [Future<void>] 异步操作
  Future<void> clearLog({DateTime? before});

  /// 获取统计信息
  ///
  /// 参数 [range] 时间范围, 可选
  /// 返回 [AuditStats] 统计信息
  AuditStats getStats({DateTimeRange? range});

  /// 获取事件数量
  ///
  /// 参数 [eventType] 事件类型, 可选
  /// 返回 [Future<int>] 事件数量
  Future<int> getCount({String? eventType});
}

/// 审计日志已满异常
class AuditLogFullException implements Exception {
  final String message;

  AuditLogFullException(this.message);

  @override
  String toString() => 'AuditLogFullException: $message';
}
