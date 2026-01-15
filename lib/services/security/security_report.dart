// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'security_types.dart';

/// 安全报告辅助类
class SecurityReport {
  /// 生成安全报告
  Map<String, dynamic> generateSecurityReport(
    List<AuditLogEntry> auditLog,
    SecurityPolicy currentPolicy,
    int days,
  ) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final recentLogs =
        auditLog.where((log) => log.timestamp.isAfter(cutoffDate)).toList();

    final actionCount = <String, int>{};
    final severityCount = <SecurityLevel, int>{};
    final dailyCount = <String, int>{};
    final threats = <AuditLogEntry>[];

    for (final log in recentLogs) {
      actionCount[log.action] = (actionCount[log.action] ?? 0) + 1;
      severityCount[log.severity] = (severityCount[log.severity] ?? 0) + 1;

      final dateKey =
          '${log.timestamp.year}-${log.timestamp.month.toString().padLeft(2, '0')}-${log.timestamp.day.toString().padLeft(2, '0')}';
      dailyCount[dateKey] = (dailyCount[dateKey] ?? 0) + 1;

      if (log.action.contains('THREAT_DETECTED')) {
        threats.add(log);
      }
    }

    return {
      'period': days,
      'totalEvents': recentLogs.length,
      'securityPolicy': currentPolicy.level.name,
      'actionCount': actionCount,
      'severityCount': severityCount.map((k, v) => MapEntry(k.name, v)),
      'dailyCount': dailyCount,
      'threats': threats.map((t) => t.toJson()).toList(),
      'recommendations': _generateRecommendations(currentPolicy, auditLog),
    };
  }

  /// 生成安全建议
  List<String> _generateRecommendations(
      SecurityPolicy policy, List<AuditLogEntry> auditLog) {
    final recommendations = <String>[];

    if (policy.level == SecurityLevel.low) {
      recommendations.add('建议提高安全级别');
    }

    if (!policy.enableEncryption) {
      recommendations.add('建议启用数据加密');
    }

    if (!policy.enableDataMasking) {
      recommendations.add('建议启用数据脱敏');
    }

    final threats = auditLog
        .where((log) => log.action.contains('THREAT_DETECTED'))
        .where((log) => log.timestamp
            .isAfter(DateTime.now().subtract(const Duration(days: 1))))
        .length;

    if (threats > 5) {
      recommendations.add('检测到多次安全威胁，建议加强监控');
    }

    return recommendations;
  }

  /// 验证备份数据安全性
  bool validateBackupSecurity(
      Map<String, dynamic> backupData, bool encryptionEnabled) {
    final sensitiveKeys = ['apiKey', 'token', 'password', 'secret'];
    bool hasSensitiveData = false;

    for (final key in sensitiveKeys) {
      if (_containsSensitiveKey(backupData, key)) {
        hasSensitiveData = true;
        break;
      }
    }

    return !hasSensitiveData || encryptionEnabled;
  }

  bool _containsSensitiveKey(Map<String, dynamic> data, String key) {
    return data.toString().toLowerCase().contains(key.toLowerCase());
  }
}
