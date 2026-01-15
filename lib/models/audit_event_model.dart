// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';
import '../abstract/i_audit_logger.dart';

part 'audit_event_model.g.dart';

/// 审计事件Hive模型
///
/// 用于持久化审计日志到本地Hive数据库
@HiveType(typeId: 10)
class AuditEventModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime timestamp;

  @HiveField(2)
  final String eventType;

  @HiveField(3)
  final String userId;

  @HiveField(4)
  final String action;

  @HiveField(5)
  final String? resource;

  @HiveField(6)
  final Map<String, dynamic>? context;

  @HiveField(7)
  final AuditEventStatusModel status;

  @HiveField(8)
  final String? errorMessage;

  AuditEventModel({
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

  /// 从接口的AuditEvent创建
  factory AuditEventModel.fromAuditEvent(AuditEvent event) {
    return AuditEventModel(
      id: event.id,
      timestamp: event.timestamp,
      eventType: event.eventType,
      userId: event.userId,
      action: event.action,
      resource: event.resource,
      context: event.context,
      status: _statusToModel(event.status),
      errorMessage: event.errorMessage,
    );
  }

  /// 转换为接口的AuditEvent
  AuditEvent toAuditEvent() {
    return AuditEvent(
      id: id,
      timestamp: timestamp,
      eventType: eventType,
      userId: userId,
      action: action,
      resource: resource,
      context: context,
      status: _modelToStatus(status),
      errorMessage: errorMessage,
    );
  }

  static AuditEventStatusModel _statusToModel(AuditEventStatus status) {
    switch (status) {
      case AuditEventStatus.success:
        return AuditEventStatusModel.success;
      case AuditEventStatus.failure:
        return AuditEventStatusModel.failure;
      case AuditEventStatus.pending:
        return AuditEventStatusModel.pending;
    }
  }

  static AuditEventStatus _modelToStatus(AuditEventStatusModel model) {
    switch (model) {
      case AuditEventStatusModel.success:
        return AuditEventStatus.success;
      case AuditEventStatusModel.failure:
        return AuditEventStatus.failure;
      case AuditEventStatusModel.pending:
        return AuditEventStatus.pending;
    }
  }
}

/// 审计事件状态Hive枚举
@HiveType(typeId: 11)
enum AuditEventStatusModel {
  @HiveField(0)
  success,

  @HiveField(1)
  failure,

  @HiveField(2)
  pending,
}
