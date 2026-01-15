// ignore_for_file: unawaited_futures, use_build_context_synchronously
import 'dart:developer' as dev;
import 'package:flutter/foundation.dart';
import 'security/security_types.dart';
import 'security/security_encryption.dart';
import 'security/security_masking.dart';
import 'security/security_validation.dart';
import 'security/security_report.dart';

export 'security/security_types.dart';

/// 安全性检查和数据保护服务
class SecurityService {
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  SecurityPolicy _currentPolicy = SecurityPolicy.defaultPolicy;
  final List<AuditLogEntry> _auditLog = [];

  final _encryption = SecurityEncryption();
  final _masking = SecurityMasking();
  final _validation = SecurityValidation();
  final _report = SecurityReport();

  static const int maxAuditLogSize = 1000;

  /// 初始化安全服务
  Future<void> initialize() async {
    await _loadSecurityPolicy();
    await _initializeEncryption();
    await _loadAuditLog();

    if (kDebugMode) {
      dev.log('安全服务已初始化 (级别: ${_currentPolicy.level.name})',
          name: 'SecurityService');
    }
  }

  /// 设置安全策略
  Future<void> setSecurityPolicy(SecurityPolicy policy) async {
    _currentPolicy = policy;
    await _saveSecurityPolicy();

    _logAuditEvent(
      action: 'SECURITY_POLICY_CHANGED',
      resource: 'system',
      metadata: {'newLevel': policy.level.name},
      severity: SecurityLevel.high,
    );
  }

  /// 加密敏感数据
  String encryptSensitiveData(String data, DataSensitivity sensitivity) {
    final encrypted = _encryption.encryptData(
        data, sensitivity, _currentPolicy.enableEncryption);

    if (encrypted != data) {
      _logAuditEvent(
        action: 'DATA_ENCRYPTED',
        resource: 'sensitive_data',
        metadata: {
          'sensitivity': sensitivity.name,
          'dataLength': data.length,
        },
      );
    }

    return encrypted;
  }

  /// 解密敏感数据
  String decryptSensitiveData(
      String encryptedData, DataSensitivity sensitivity) {
    final decrypted = _encryption.decryptData(
        encryptedData, sensitivity, _currentPolicy.enableEncryption);

    if (decrypted != encryptedData) {
      _logAuditEvent(
        action: 'DATA_DECRYPTED',
        resource: 'sensitive_data',
        metadata: {'sensitivity': sensitivity.name},
      );
    }

    return decrypted;
  }

  /// 脱敏显示敏感信息
  String maskSensitiveData(String data, DataSensitivity sensitivity) {
    return _masking.maskSensitiveData(
        data, sensitivity, _currentPolicy.enableDataMasking);
  }

  /// 验证API密钥安全性
  SecurityValidationResult validateApiKeySecurity(String apiKey) {
    final result = _validation.validateApiKeySecurity(apiKey);

    _logAuditEvent(
      action: 'API_KEY_VALIDATED',
      resource: 'api_key',
      metadata: {
        'securityLevel': result.securityLevel.name,
        'issueCount': result.issues.length,
      },
      severity: result.securityLevel,
    );

    return result;
  }

  /// 验证输入数据安全性
  bool validateInputSecurity(String input) {
    if (!_validation.validateInputSecurity(input)) {
      String threatType = 'unknown';
      if (input.contains(
          RegExp(r'\b(SELECT|INSERT|UPDATE|DELETE)\b', caseSensitive: false))) {
        threatType = 'sql_injection_attempt';
      } else if (input.contains(RegExp(r'<script', caseSensitive: false))) {
        threatType = 'xss_attempt';
      } else if (input.length > 10000) {
        threatType = 'oversized_input';
      }

      _logAuditEvent(
        action: 'SECURITY_THREAT_DETECTED',
        resource: 'user_input',
        metadata: {'threat': threatType},
        severity: threatType == 'oversized_input'
            ? SecurityLevel.medium
            : SecurityLevel.high,
      );

      return false;
    }

    return true;
  }

  /// 生成安全的随机字符串
  String generateSecureRandomString(int length) {
    return _encryption.generateSecureRandomString(length);
  }

  /// 记录安全事件
  void logSecurityEvent(
    String action,
    String resource, {
    Map<String, dynamic>? metadata,
    SecurityLevel severity = SecurityLevel.medium,
  }) {
    _logAuditEvent(
      action: action,
      resource: resource,
      metadata: metadata ?? {},
      severity: severity,
    );
  }

  /// 获取安全报告
  Map<String, dynamic> getSecurityReport({int days = 7}) {
    return _report.generateSecurityReport(_auditLog, _currentPolicy, days);
  }

  /// 清理审计日志
  Future<void> cleanupAuditLog({int keepDays = 30}) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: keepDays));
    _auditLog.removeWhere((log) => log.timestamp.isBefore(cutoffDate));
    await _saveAuditLog();
  }

  /// 数据备份前的安全检查
  Future<bool> validateBackupSecurity(Map<String, dynamic> backupData) async {
    final isValid = _report.validateBackupSecurity(
        backupData, _currentPolicy.enableEncryption);

    if (!isValid && backupData.toString().toLowerCase().contains('apikey')) {
      _logAuditEvent(
        action: 'BACKUP_SECURITY_CHECK',
        resource: 'backup_data',
        metadata: {'hasSensitiveData': true},
        severity: SecurityLevel.high,
      );
    }

    return isValid;
  }

  /// 私有方法

  void _logAuditEvent({
    required String action,
    required String resource,
    Map<String, dynamic> metadata = const {},
    SecurityLevel severity = SecurityLevel.medium,
  }) {
    if (!_currentPolicy.enableAuditLog) return;

    final entry = AuditLogEntry(
      id: generateSecureRandomString(16),
      action: action,
      resource: resource,
      userId: 'default_user',
      timestamp: DateTime.now(),
      metadata: metadata,
      severity: severity,
    );

    _auditLog.add(entry);

    if (_auditLog.length > maxAuditLogSize) {
      _auditLog.removeAt(0);
    }

    _saveAuditLog();
  }

  Future<void> _loadSecurityPolicy() async {
    // 从存储加载安全策略（简化处理）
  }

  Future<void> _saveSecurityPolicy() async {
    // 保存安全策略到存储（简化处理）
  }

  Future<void> _initializeEncryption() async {
    if (_currentPolicy.enableEncryption) {
      _encryption.getEncryptionKey();
    }
  }

  Future<void> _loadAuditLog() async {
    // 从存储加载审计日志（简化处理）
  }

  Future<void> _saveAuditLog() async {
    // 保存审计日志到存储（简化处理）
  }
}
