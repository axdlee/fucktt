// ignore_for_file: prefer_const_declarations
// ignore_for_file: avoid_relative_lib_imports
// ignore_for_file: prefer_single_quotes
// T111 [US3]: MockSecurityService
// 用途：为测试提供可控的SecurityService模拟对象

import '../../lib/abstract/i_security_service.dart';

/// MockSecurityService - 用于测试的安全服务模拟
class MockSecurityService implements ISecurityService {
  String _encryptKey = 'mock-encryption-key-32-bytes-long';
  int _keyRotationDays = 90;
  bool _enableKeyRotation = true;

  // 可配置的行为
  bool shouldThrowOnEncrypt = false;
  bool shouldThrowOnDecrypt = false;
  bool shouldThrowOnRotateKey = false;
  Exception? encryptException;
  Exception? decryptException;
  Exception? rotateKeyException;

  // 记录操作历史
  final List<String> auditLog = [];
  final List<String> encryptedData = [];
  final List<String> decryptedData = [];

  MockSecurityService({
    String? encryptKey,
    int? keyRotationDays,
    bool? enableKeyRotation,
  }) {
    if (encryptKey != null) _encryptKey = encryptKey;
    if (keyRotationDays != null) _keyRotationDays = keyRotationDays;
    if (enableKeyRotation != null) _enableKeyRotation = enableKeyRotation;
  }

  @override
  String get encryptKey => _encryptKey;

  @override
  int get keyRotationDays => _keyRotationDays;

  @override
  bool get enableKeyRotation => _enableKeyRotation;

  @override
  String encrypt(String plaintext, {String? key}) {
    if (plaintext.isEmpty) {
      throw ArgumentError('Plaintext cannot be empty');
    }

    if (shouldThrowOnEncrypt) {
      throw encryptException ?? SecurityException('Mock encryption error');
    }

    // 模拟加密：简单的Base64编码 + 前缀
    final effectiveKey = key ?? _encryptKey;
    final encrypted =
        'ENCRYPTED:$plaintext:KEY:${effectiveKey.substring(0, 8)}';
    encryptedData.add(encrypted);
    return encrypted;
  }

  @override
  String decrypt(String ciphertext, {String? key}) {
    if (ciphertext.isEmpty) {
      throw ArgumentError('Ciphertext cannot be empty');
    }

    if (shouldThrowOnDecrypt) {
      throw decryptException ?? SecurityException('Mock decryption error');
    }

    // 模拟解密：检查格式并提取原文
    if (!ciphertext.startsWith('ENCRYPTED:')) {
      throw SecurityException('Invalid ciphertext format');
    }

    final parts = ciphertext.split(':');
    if (parts.length < 4) {
      throw SecurityException('Invalid ciphertext format');
    }

    final plaintext = parts[1];
    decryptedData.add(plaintext);
    return plaintext;
  }

  @override
  String maskSensitive(String data, {List<String>? patterns}) {
    if (data.isEmpty) {
      throw ArgumentError('Data cannot be empty');
    }

    var masked = data;

    // 默认脱敏模式
    final defaultPatterns = patterns ??
        [
          r'sk-[a-zA-Z0-9]{48}', // API密钥
          r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b', // 邮箱
          r'\b\d{3}-\d{2}-\d{4}\b', // SSN
          r'\b\d{4}[-\s]?\d{4}[-\s]?\d{4}[-\s]?\d{4}\b', // 信用卡号
        ];

    for (final pattern in defaultPatterns) {
      final regex = RegExp(pattern);
      masked = masked.replaceAllMapped(
        regex,
        (match) => '*' * match.group(0)!.length,
      );
    }

    return masked;
  }

  @override
  ValidationResult validateApiKey(String apiKey) {
    if (apiKey.isEmpty) {
      throw ArgumentError('API key cannot be empty');
    }

    final errors = <String>[];
    final warnings = <String>[];

    // 检查长度
    if (apiKey.length < 16) {
      errors.add('API key must be at least 16 characters');
    }

    // 检查复杂度
    if (!RegExp(r'[A-Z]').hasMatch(apiKey)) {
      warnings.add('API key should contain uppercase letters');
    }
    if (!RegExp(r'[a-z]').hasMatch(apiKey)) {
      warnings.add('API key should contain lowercase letters');
    }
    if (!RegExp(r'[0-9]').hasMatch(apiKey)) {
      warnings.add('API key should contain numbers');
    }

    // 检查常见格式
    ApiKeyStrength strength;
    if (apiKey.length >= 32 && warnings.isEmpty) {
      strength = ApiKeyStrength.strong;
    } else if (apiKey.length >= 24 && warnings.length <= 1) {
      strength = ApiKeyStrength.medium;
    } else {
      strength = ApiKeyStrength.weak;
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
      metadata: {'strength': strength.name},
    );
  }

  @override
  ValidationResult validateInput(String input, ValidationRule rule) {
    if (input.isEmpty) {
      throw ArgumentError('Input cannot be empty');
    }

    final errors = <String>[];
    final warnings = <String>[];

    // 检查长度
    if (rule.minLength != null && input.length < rule.minLength!) {
      errors.add(rule.errorMessage ??
          'Input must be at least ${rule.minLength} characters');
    }
    if (rule.maxLength != null && input.length > rule.maxLength!) {
      errors.add(rule.errorMessage ??
          'Input must be at most ${rule.maxLength} characters');
    }

    // 检查模式
    final regex = RegExp(rule.pattern);
    if (!regex.hasMatch(input)) {
      errors.add(rule.errorMessage ?? 'Input does not match required pattern');
    }

    // 检查危险模式
    final dangerousPatterns = [
      r"(?i)(select|insert|update|delete|drop|create|alter)\s",
      r"(?i)<script[^>]*>.*?</script>",
      r"(?i)javascript:",
      r"(?i)on\w+\s*=",
    ];

    for (final pattern in dangerousPatterns) {
      if (RegExp(pattern).hasMatch(input)) {
        errors.add('Input contains potentially dangerous content');
        break;
      }
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  @override
  Future<void> rotateKey() async {
    if (shouldThrowOnRotateKey) {
      throw rotateKeyException ?? SecurityException('Mock key rotation error');
    }

    // 模拟密钥轮换
    _encryptKey = generateKey();
    await auditOperation(
        'key_rotation', {'timestamp': DateTime.now().toIso8601String()});
  }

  @override
  Future<void> auditOperation(
      String action, Map<String, dynamic>? context) async {
    if (action.isEmpty) {
      throw ArgumentError('Action cannot be empty');
    }

    final logEntry = 'AUDIT: $action at ${DateTime.now()}';
    auditLog.add(logEntry);
  }

  @override
  Future<void> logAuthenticationEvent({
    required String userId,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? context,
  }) async {
    if (userId.isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }

    final logEntry =
        'AUTH: user=$userId, success=$success, error=$errorMessage';
    auditLog.add(logEntry);
  }

  @override
  Future<void> logAuthorizationEvent({
    required String userId,
    required String resource,
    required String action,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? context,
  }) async {
    if (userId.isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }
    if (resource.isEmpty) {
      throw ArgumentError('Resource cannot be empty');
    }

    final logEntry =
        'AUTHZ: user=$userId, resource=$resource, action=$action, success=$success';
    auditLog.add(logEntry);
  }

  @override
  Future<void> logDataAccessEvent({
    required String userId,
    required String resource,
    required String action,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? context,
  }) async {
    if (userId.isEmpty) {
      throw ArgumentError('User ID cannot be empty');
    }

    final logEntry =
        'DATA: user=$userId, resource=$resource, action=$action, success=$success';
    auditLog.add(logEntry);
  }

  @override
  Future<void> logConfigurationChangeEvent({
    required String userId,
    required String configKey,
    dynamic oldValue,
    dynamic newValue,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? context,
  }) async {
    final logEntry =
        'CONFIG: user=$userId, key=$configKey, old=$oldValue, new=$newValue, success=$success, error=$errorMessage';
    auditLog.add(logEntry);
  }

  @override
  String generateKey() {
    // 生成32字节的随机密钥（Base64编码）
    final chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
    final random = DateTime.now().millisecondsSinceEpoch;
    var key = '';
    for (var i = 0; i < 44; i++) {
      key += chars[(random + i) % chars.length];
    }
    return key;
  }

  @override
  bool validateKeyFormat(String key) {
    if (key.isEmpty) {
      throw ArgumentError('Key cannot be empty');
    }

    // 检查Base64格式和长度
    final base64Regex = RegExp(r'^[A-Za-z0-9+/]+=*$');
    return base64Regex.hasMatch(key) && key.length >= 32;
  }

  // 测试辅助方法

  /// 重置为初始状态
  void reset() {
    _encryptKey = 'mock-encryption-key-32-bytes-long';
    _keyRotationDays = 90;
    _enableKeyRotation = true;
    shouldThrowOnEncrypt = false;
    shouldThrowOnDecrypt = false;
    shouldThrowOnRotateKey = false;
    encryptException = null;
    decryptException = null;
    rotateKeyException = null;
    auditLog.clear();
    encryptedData.clear();
    decryptedData.clear();
  }

  /// 获取审计日志数量
  int getAuditLogCount() => auditLog.length;

  /// 获取加密操作数量
  int getEncryptCount() => encryptedData.length;

  /// 获取解密操作数量
  int getDecryptCount() => decryptedData.length;

  /// 清除审计日志
  void clearAuditLog() => auditLog.clear();
}
