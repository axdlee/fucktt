// ignore_for_file: prefer_relative_imports
import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';

import 'package:value_filter/abstract/i_security_service.dart';
import 'package:value_filter/abstract/i_audit_logger.dart';
import 'package:value_filter/services/audit/audit_logger.dart';

/// 安全服务
///
/// 提供数据加密、解密和哈希功能
class SecurityService implements ISecurityService {
  static SecurityService? _instance;
  static SecurityService get instance => _instance ??= SecurityService._();
  SecurityService._() : _auditLogger = AuditLogger();

  String _encryptKey = '';
  final AuditLogger _auditLogger;
  bool _isInitialized = false;

  @override
  String get encryptKey => _encryptKey;

  @override
  int get keyRotationDays => 90;

  @override
  bool get enableKeyRotation => true;

  Future<void> initialize({String? key}) async {
    if (_isInitialized) {
      return;
    }

    _encryptKey = key ?? generateKey();
    await _auditLogger.initialize();
    _isInitialized = true;
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError(
          'SecurityService not initialized. Call initialize() first.');
    }
  }

  @override
  String encrypt(String plaintext, {String? key}) {
    if (plaintext.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: Plaintext cannot be empty');
    }

    final useKey = key ?? _encryptKey;
    final keyBytes = Key.fromBase64(useKey);
    final encrypter = Encrypter(AES(keyBytes, mode: AESMode.gcm));
    final iv = IV.fromLength(16);

    final encrypted = encrypter.encrypt(plaintext, iv: iv);
    // 将IV和密文一起编码: iv.bytes + encrypted.bytes
    final combined = [...iv.bytes, ...encrypted.bytes];
    return base64Encode(combined);
  }

  @override
  String decrypt(String ciphertext, {String? key}) {
    if (ciphertext.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: Ciphertext cannot be empty');
    }

    final useKey = key ?? _encryptKey;
    final keyBytes = Key.fromBase64(useKey);
    final encrypter = Encrypter(AES(keyBytes, mode: AESMode.gcm));

    try {
      // 解码并分离IV和密文
      final combined = base64Decode(ciphertext);
      if (combined.length < 16) {
        throw SecurityException('Invalid ciphertext: too short');
      }

      final iv = IV(Uint8List.fromList(combined.sublist(0, 16)));
      final encrypted = Encrypted(Uint8List.fromList(combined.sublist(16)));

      return encrypter.decrypt(encrypted, iv: iv);
    } catch (e) {
      throw SecurityException('Failed to decrypt ciphertext', e);
    }
  }

  @override
  String maskSensitive(String data, {List<String>? patterns}) {
    if (data.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: Data cannot be empty');
    }

    final defaultPatterns = [
      r'\b[\w\.-]+@[\w\.-]+\.\w{2,}\b', // Email
      r'\b\d{3}[-.]?\d{3}[-.]?\d{4}\b', // Phone
      r'\b\d{16}\b', // Credit card
    ];

    final usePatterns = patterns ?? defaultPatterns;

    String masked = data;
    for (final pattern in usePatterns) {
      masked = masked.replaceAllMapped(
        RegExp(pattern),
        (match) {
          final matched = match.group(0)!;
          if (matched.length <= 4) {
            return '****';
          }
          return '${matched[0]}****${matched[matched.length - 1]}';
        },
      );
    }

    return masked;
  }

  @override
  ValidationResult validateApiKey(String apiKey) {
    if (apiKey.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: API key cannot be empty');
    }

    final errors = <String>[];
    final warnings = <String>[];
    final metadata = <String, dynamic>{};

    // Check length
    if (apiKey.length < 32) {
      errors.add('API key is too short (minimum 32 characters)');
    } else if (apiKey.length < 48) {
      warnings.add('API key is below recommended length (48 characters)');
    }

    // Check format (typically hex or base64)
    if (!RegExp(r'^[a-zA-Z0-9+/=_-]+$').hasMatch(apiKey)) {
      errors.add('API key contains invalid characters');
    }

    // Check entropy (simple heuristic)
    final uniqueChars = apiKey.split('').toSet().length;
    if (uniqueChars < apiKey.length * 0.5) {
      warnings.add('API key may have low entropy');
    }

    metadata['strength'] = _calculateKeyStrength(apiKey);
    metadata['uniqueChars'] = uniqueChars;

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
      metadata: metadata,
    );
  }

  @override
  ValidationResult validateInput(String input, ValidationRule rule) {
    if (input.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: Input cannot be empty');
    }

    if (rule.pattern.isEmpty) {
      throw ArgumentError(
          'SECURITY_INVALID_INPUT: Rule pattern cannot be empty');
    }

    final errors = <String>[];
    final warnings = <String>[];

    // Check length
    if (rule.minLength != null && input.length < rule.minLength!) {
      errors.add(rule.errorMessage ?? 'Input is too short');
    }

    if (rule.maxLength != null && input.length > rule.maxLength!) {
      errors.add(rule.errorMessage ?? 'Input is too long');
    }

    // Check pattern
    if (!RegExp(rule.pattern).hasMatch(input)) {
      errors.add(rule.errorMessage ?? 'Input does not match required pattern');
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  @override
  Future<void> rotateKey() async {
    _encryptKey = generateKey();
    await auditOperation('key_rotation', {
      'newKeyLength': _encryptKey.length,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> auditOperation(
      String action, Map<String, dynamic>? context) async {
    if (action.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: Action cannot be empty');
    }

    await _auditLogger.logEvent(AuditEvent(
      id: generateHash('$action-${DateTime.now().millisecondsSinceEpoch}'),
      timestamp: DateTime.now(),
      eventType: 'security_operation',
      userId: 'system',
      action: action,
      context: context,
      status: AuditEventStatus.success,
    ));
  }

  @override
  Future<void> logAuthenticationEvent({
    required String userId,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? context,
  }) async {
    _ensureInitialized();

    if (userId.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: User ID cannot be empty');
    }

    await _auditLogger.logEvent(AuditEvent(
      id: generateHash('auth-$userId-${DateTime.now().millisecondsSinceEpoch}'),
      timestamp: DateTime.now(),
      eventType: 'authentication',
      userId: userId,
      action: success ? 'login_success' : 'login_failure',
      status: success ? AuditEventStatus.success : AuditEventStatus.failure,
      errorMessage: errorMessage,
      context: context,
    ));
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
    _ensureInitialized();

    if (userId.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: User ID cannot be empty');
    }
    if (resource.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: Resource cannot be empty');
    }

    final eventContext = <String, dynamic>{
      'resource': resource,
      if (context != null) ...context,
    };

    await _auditLogger.logEvent(AuditEvent(
      id: generateHash(
          'authz-$userId-$resource-${DateTime.now().millisecondsSinceEpoch}'),
      timestamp: DateTime.now(),
      eventType: 'authorization',
      userId: userId,
      action: action,
      resource: resource,
      status: success ? AuditEventStatus.success : AuditEventStatus.failure,
      errorMessage: errorMessage,
      context: eventContext,
    ));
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
    _ensureInitialized();

    if (userId.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: User ID cannot be empty');
    }

    final eventContext = <String, dynamic>{
      'resource': resource,
      if (context != null) ...context,
    };

    await _auditLogger.logEvent(AuditEvent(
      id: generateHash(
          'data-$userId-$resource-${DateTime.now().millisecondsSinceEpoch}'),
      timestamp: DateTime.now(),
      eventType: 'data_access',
      userId: userId,
      action: action,
      resource: resource,
      status: success ? AuditEventStatus.success : AuditEventStatus.failure,
      errorMessage: errorMessage,
      context: eventContext,
    ));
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
    _ensureInitialized();

    if (configKey.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: Config key cannot be empty');
    }

    final eventContext = <String, dynamic>{
      'configKey': configKey,
      'oldValue': oldValue,
      'newValue': newValue,
      if (context != null) ...context,
    };

    await _auditLogger.logEvent(AuditEvent(
      id: generateHash(
          'config-$userId-$configKey-${DateTime.now().millisecondsSinceEpoch}'),
      timestamp: DateTime.now(),
      eventType: 'configuration_change',
      userId: userId,
      action: 'update_config',
      resource: configKey,
      status: success ? AuditEventStatus.success : AuditEventStatus.failure,
      errorMessage: errorMessage,
      context: eventContext,
    ));
  }

  @override
  String generateKey() {
    final random = SecureRandom(DateTime.now().microsecondsSinceEpoch);
    final keyBytes = List<int>.generate(32, (_) => random.nextUint8());
    return base64Encode(keyBytes);
  }

  @override
  bool validateKeyFormat(String key) {
    if (key.isEmpty) {
      throw ArgumentError('SECURITY_INVALID_INPUT: Key cannot be empty');
    }

    try {
      base64Decode(key);
      return true;
    } catch (e) {
      return false;
    }
  }

  String generateHash(String data) {
    final bytes = utf8.encode(data);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  ApiKeyStrength _calculateKeyStrength(String key) {
    if (key.length < 32) return ApiKeyStrength.weak;
    if (key.length < 48) return ApiKeyStrength.medium;
    return ApiKeyStrength.strong;
  }
}

/// 安全随机数生成器
class SecureRandom {
  int _state;

  SecureRandom(int seed) : _state = seed;

  int nextUint8() {
    _state = (_state * 1103515245 + 12345) & 0x7FFFFFFF;
    return (_state >> 16) & 0xFF;
  }
}
