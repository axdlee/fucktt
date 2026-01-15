// ignore_for_file: prefer_const_constructors
// ignore_for_file: dangling_library_doc_comments
// ignore_for_file: valid_regexps
// ignore_for_file: prefer_single_quotes
/// 安全验证辅助类
///
/// 集成 SecurityService 的验证功能，为UI提供统一的输入验证
import '../services/security/security_service.dart';
import '../abstract/i_security_service.dart';

class ValidationHelper {
  static final _securityService = SecurityService.instance;

  /// 初始化安全服务
  static Future<void> initialize() async {
    await _securityService.initialize();
  }

  /// 验证API密钥
  ///
  /// 参数 [apiKey] API密钥
  /// 返回 [String?] 验证错误信息，null表示验证通过
  static String? validateApiKey(String? apiKey) {
    if (apiKey == null || apiKey.trim().isEmpty) {
      return 'API密钥不能为空';
    }

    try {
      final result = _securityService.validateApiKey(apiKey);
      if (!result.isValid) {
        return result.errors.join('\n');
      }
      // 如果有警告，返回警告信息（但允许提交）
      if (result.warnings.isNotEmpty) {
        return result.warnings.join('\n');
      }
      return null;
    } catch (e) {
      return 'API密钥验证失败：$e';
    }
  }

  /// 验证URL（使用 SecurityService 的输入验证）
  ///
  /// 参数 [url] URL字符串
  /// 返回 [String?] 验证错误信息，null表示验证通过
  static String? validateUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      return 'URL不能为空';
    }

    // 基础URL验证
    final parsedUri = Uri.tryParse(url.trim());
    if (parsedUri == null || !parsedUri.isAbsolute) {
      return '请输入有效的URL地址';
    }

    // 使用 SecurityService 验证URL格式（防止注入）
    try {
      final result = _securityService.validateInput(
        url.trim(),
        ValidationRule(
          name: 'url',
          pattern: r'^https?://[^\s/$.?#].[^\s]*$',
          errorMessage: 'URL格式不正确',
        ),
      );

      if (!result.isValid) {
        return result.errors.join('\n');
      }
      return null;
    } catch (e) {
      return 'URL验证失败：$e';
    }
  }

  /// 验证文本输入（防止XSS和注入）
  ///
  /// 参数 [text] 输入文本
  /// 参数 [fieldName] 字段名称（用于错误提示）
  /// 参数 [allowHtml] 是否允许HTML（默认不允许）
  /// 返回 [String?] 验证错误信息，null表示验证通过
  static String? validateText(
    String? text, {
    required String fieldName,
    bool allowHtml = false,
    int? minLength,
    int? maxLength,
  }) {
    if (text == null || text.trim().isEmpty) {
      return '$fieldName不能为空';
    }

    final trimmedText = text.trim();

    // 长度验证
    if (minLength != null && trimmedText.length < minLength) {
      return '$fieldName长度不能少于$minLength个字符';
    }
    if (maxLength != null && trimmedText.length > maxLength) {
      return '$fieldName长度不能超过$maxLength个字符';
    }

    // XSS检查
    if (!allowHtml) {
      if (containsXSS(trimmedText)) {
        return '$fieldName包含不安全的内容';
      }
      if (containsSQLInjection(trimmedText)) {
        return '$fieldName包含不安全的内容';
      }
    }

    // 安全验证（防止XSS和注入）
    try {
      final result = _securityService.validateInput(
        trimmedText,
        ValidationRule(
          name: fieldName.toLowerCase(),
          pattern: r'.+', // 允许所有字符，通过XSS/SQL注入检查
          errorMessage: '$fieldName包含非法字符',
          minLength: minLength,
          maxLength: maxLength,
        ),
      );

      if (!result.isValid) {
        return result.errors.join('\n');
      }
      return null;
    } catch (e) {
      return '$fieldName验证失败：$e';
    }
  }

  /// 验证邮箱地址
  ///
  /// 参数 [email] 邮箱地址
  /// 返回 [String?] 验证错误信息，null表示验证通过
  static String? validateEmail(String? email) {
    if (email == null || email.trim().isEmpty) {
      return '邮箱地址不能为空';
    }

    // 基础邮箱格式验证
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(email.trim())) {
      return '请输入有效的邮箱地址';
    }

    return null;
  }

  /// 验证电话号码
  ///
  /// 参数 [phone] 电话号码
  /// 返回 [String?] 验证错误信息，null表示验证通过
  static String? validatePhone(String? phone) {
    if (phone == null || phone.trim().isEmpty) {
      return '电话号码不能为空';
    }

    // 简单的手机号验证（11位数字）
    final phoneRegex = RegExp(r'^1[3-9]\d{9}$');
    if (!phoneRegex.hasMatch(phone.trim())) {
      return '请输入有效的手机号码';
    }

    return null;
  }

  /// 验证数字输入
  ///
  /// 参数 [value] 数字字符串
  /// 参数 [fieldName] 字段名称
  /// 参数 [min] 最小值
  /// 参数 [max] 最大值
  /// 返回 [String?] 验证错误信息，null表示验证通过
  static String? validateNumber(
    String? value, {
    required String fieldName,
    double? min,
    double? max,
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName不能为空';
    }

    final num = double.tryParse(value.trim());
    if (num == null) {
      return '请输入有效的数字';
    }

    if (min != null && num < min) {
      return '$fieldName不能小于$min';
    }
    if (max != null && num > max) {
      return '$fieldName不能大于$max';
    }

    return null;
  }

  /// 脱敏敏感信息
  ///
  /// 参数 [data] 原始数据
  /// 参数 [patterns] 自定义脱敏模式
  /// 返回 [String] 脱敏后的数据
  static String maskSensitiveData(String data, {List<String>? patterns}) {
    return _securityService.maskSensitive(data, patterns: patterns);
  }

  /// 检查输入是否包含危险字符（SQL注入、XSS等）
  ///
  /// 参数 [input] 输入字符串
  /// 返回 [bool] true表示包含危险字符
  static bool containsDangerousCharacters(String input) {
    final dangerousPatterns = [
      RegExp(
          r"(?i)(select|insert|update|delete|drop|create|alter|exec|execute)\s"),
      RegExp(r"(?i)<script[^>]*>.*?</script>"),
      RegExp(r"(?i)javascript:"),
      RegExp(r"(?i)on\w+\s*="),
      RegExp(r"(?i)(union|union all)\s+select"),
      RegExp(r"(?i);?\s*(drop|delete|truncate|alter)\s+"),
      RegExp(r"""(?i)('|"|\\)"""),
    ];

    for (final pattern in dangerousPatterns) {
      if (pattern.hasMatch(input)) {
        return true;
      }
    }
    return false;
  }

  /// 检查输入是否包含XSS攻击特征
  ///
  /// 参数 [input] 输入字符串
  /// 返回 [bool] true表示包含XSS攻击特征
  static bool containsXSS(String input) {
    final xssPatterns = [
      RegExp(r"<\s*script[^>]*>.*?<\s*/\s*script\s*>", caseSensitive: false),
      RegExp(r"javascript\s*:", caseSensitive: false),
      RegExp(r"on\w+\s*=", caseSensitive: false),
      RegExp(r"<\s*iframe[^>]*>", caseSensitive: false),
      RegExp(r"<\s*object[^>]*>", caseSensitive: false),
      RegExp(r"<\s*embed[^>]*>", caseSensitive: false),
      RegExp(r"<\s*link[^>]*>", caseSensitive: false),
    ];

    for (final pattern in xssPatterns) {
      if (pattern.hasMatch(input)) {
        return true;
      }
    }
    return false;
  }

  /// 检查输入是否包含SQL注入特征
  ///
  /// 参数 [input] 输入字符串
  /// 返回 [bool] true表示包含SQL注入特征
  static bool containsSQLInjection(String input) {
    final sqlPatterns = [
      RegExp(r"""(?i)('|"|\\)"""),
      RegExp(r"(?i)(--|#|/\*|\*/)", caseSensitive: false),
      RegExp(r"(?i)(or|and)\s+\d+\s*=\s*\d+", caseSensitive: false),
      RegExp(
          r"(?i)(select|insert|update|delete|drop|create|alter|exec|execute)\s",
          caseSensitive: false),
      RegExp(r"(?i)(union|union all)\s+select", caseSensitive: false),
      RegExp(r"(?i);?\s*(drop|delete|truncate|alter)\s+", caseSensitive: false),
    ];

    for (final pattern in sqlPatterns) {
      if (pattern.hasMatch(input)) {
        return true;
      }
    }
    return false;
  }
}
