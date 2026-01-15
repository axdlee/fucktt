// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
/// 加密算法
enum EncryptionMethod {
  aes256Cbc,
  aes256Gcm,
  aes256Ecb,
}

/// 验证规则
class ValidationRule {
  final String name;
  final String pattern;
  final String? errorMessage;
  final int? minLength;
  final int? maxLength;

  const ValidationRule({
    required this.name,
    required this.pattern,
    this.errorMessage,
    this.minLength,
    this.maxLength,
  });
}

/// 验证结果
class ValidationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;
  final Map<String, dynamic>? metadata;

  const ValidationResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
    this.metadata,
  });
}

/// 密钥强度
enum ApiKeyStrength {
  weak,
  medium,
  strong,
}

/// 安全服务接口
abstract class ISecurityService {
  /// 获取加密密钥
  String get encryptKey;

  /// 获取密钥轮换周期(天)
  int get keyRotationDays;

  /// 获取是否启用密钥轮换
  bool get enableKeyRotation;

  /// 加密数据
  ///
  /// 参数 [plaintext] 明文, 不能为空
  /// 参数 [key] 加密密钥, 可选, 默认使用默认密钥
  /// 返回 [String] 密文
  /// 抛出 [ArgumentError] 如果plaintext为空
  /// 抛出 [SecurityException] 如果加密失败
  String encrypt(String plaintext, {String? key});

  /// 解密数据
  ///
  /// 参数 [ciphertext] 密文, 不能为空
  /// 参数 [key] 解密密钥, 可选, 默认使用默认密钥
  /// 返回 [String] 明文
  /// 抛出 [ArgumentError] 如果ciphertext为空
  /// 抛出 [SecurityException] 如果解密失败或密钥错误
  String decrypt(String ciphertext, {String? key});

  /// 脱敏敏感信息
  ///
  /// 参数 [data] 原始数据, 不能为空
  /// 参数 [patterns] 脱敏模式, 可选, 默认使用内置模式
  /// 返回 [String] 脱敏后的数据
  /// 抛出 [ArgumentError] 如果data为空
  String maskSensitive(String data, {List<String>? patterns});

  /// 验证API密钥
  ///
  /// 参数 [apiKey] API密钥, 不能为空
  /// 返回 [ValidationResult] 验证结果
  /// 抛出 [ArgumentError] 如果apiKey为空
  ValidationResult validateApiKey(String apiKey);

  /// 验证输入
  ///
  /// 参数 [input] 输入数据, 不能为空
  /// 参数 [rule] 验证规则, 不能为null
  /// 返回 [ValidationResult] 验证结果
  /// 抛出 [ArgumentError] 如果input为空或rule为null
  ValidationResult validateInput(String input, ValidationRule rule);

  /// 轮换密钥
  ///
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [SecurityException] 如果轮换失败
  Future<void> rotateKey();

  /// 审计操作
  ///
  /// 参数 [action] 操作名称, 不能为空
  /// 参数 [context] 上下文信息, 可选
  /// 返回 [Future<void>] 异步操作
  /// 抛出 [ArgumentError] 如果action为空
  Future<void> auditOperation(String action, Map<String, dynamic>? context);

  /// 记录认证事件
  ///
  /// 参数 [userId] 用户ID
  /// 参数 [success] 是否成功
  /// 参数 [errorMessage] 错误信息（如果失败）
  /// 参数 [context] 额外上下文信息
  Future<void> logAuthenticationEvent({
    required String userId,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? context,
  });

  /// 记录授权事件
  ///
  /// 参数 [userId] 用户ID
  /// 参数 [resource] 资源路径
  /// 参数 [action] 操作类型
  /// 参数 [success] 是否成功
  /// 参数 [errorMessage] 错误信息（如果失败）
  /// 参数 [context] 额外上下文信息
  Future<void> logAuthorizationEvent({
    required String userId,
    required String resource,
    required String action,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? context,
  });

  /// 记录数据访问事件
  ///
  /// 参数 [userId] 用户ID
  /// 参数 [resource] 资源路径
  /// 参数 [action] 操作类型
  /// 参数 [success] 是否成功
  /// 参数 [errorMessage] 错误信息（如果失败）
  /// 参数 [context] 额外上下文信息
  Future<void> logDataAccessEvent({
    required String userId,
    required String resource,
    required String action,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? context,
  });

  /// 记录配置变更事件
  ///
  /// 参数 [userId] 用户ID
  /// 参数 [configKey] 配置键
  /// 参数 [oldValue] 旧值
  /// 参数 [newValue] 新值
  /// 参数 [success] 是否成功
  /// 参数 [errorMessage] 错误信息（如果失败）
  /// 参数 [context] 额外上下文信息
  Future<void> logConfigurationChangeEvent({
    required String userId,
    required String configKey,
    dynamic oldValue,
    dynamic newValue,
    required bool success,
    String? errorMessage,
    Map<String, dynamic>? context,
  });

  /// 生成随机密钥
  ///
  /// 返回 [String] 随机密钥(Base64编码)
  String generateKey();

  /// 验证密钥格式
  ///
  /// 参数 [key] 密钥, 不能为空
  /// 返回 [bool] 是否有效
  /// 抛出 [ArgumentError] 如果key为空
  bool validateKeyFormat(String key);
}

/// 安全异常
class SecurityException implements Exception {
  final String message;
  final dynamic innerException;

  SecurityException(this.message, [this.innerException]);

  @override
  String toString() => 'SecurityException: $message';
}
