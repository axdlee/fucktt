// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 安全级别枚举
enum SecurityLevel {
  low,
  medium,
  high,
  maximum,
}

/// 数据敏感度枚举
enum DataSensitivity {
  public,
  internal,
  confidential,
  secret,
}

/// 安全策略配置
class SecurityPolicy {
  final SecurityLevel level;
  final bool enableEncryption;
  final bool enableDataMasking;
  final bool enableAuditLog;
  final Duration sessionTimeout;
  final int maxFailedAttempts;

  const SecurityPolicy({
    required this.level,
    required this.enableEncryption,
    required this.enableDataMasking,
    required this.enableAuditLog,
    required this.sessionTimeout,
    required this.maxFailedAttempts,
  });

  static const SecurityPolicy defaultPolicy = SecurityPolicy(
    level: SecurityLevel.medium,
    enableEncryption: true,
    enableDataMasking: true,
    enableAuditLog: true,
    sessionTimeout: Duration(hours: 24),
    maxFailedAttempts: 5,
  );
}

/// 审计日志条目
class AuditLogEntry {
  final String id;
  final String action;
  final String resource;
  final String userId;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;
  final SecurityLevel severity;

  AuditLogEntry({
    required this.id,
    required this.action,
    required this.resource,
    required this.userId,
    required this.timestamp,
    this.metadata = const {},
    this.severity = SecurityLevel.medium,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action,
      'resource': resource,
      'userId': userId,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
      'severity': severity.name,
    };
  }
}

/// 安全验证结果
class SecurityValidationResult {
  final bool isValid;
  final SecurityLevel securityLevel;
  final List<String> issues;

  SecurityValidationResult({
    required this.isValid,
    required this.securityLevel,
    required this.issues,
  });
}
