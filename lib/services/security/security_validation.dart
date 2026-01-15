// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'security_types.dart';

/// 安全验证辅助类
class SecurityValidation {
  /// 验证API密钥安全性
  SecurityValidationResult validateApiKeySecurity(String apiKey) {
    final issues = <String>[];
    SecurityLevel level = SecurityLevel.high;

    if (apiKey.length < 20) {
      issues.add('API密钥长度过短');
      level = SecurityLevel.low;
    }

    if (!_hasGoodComplexity(apiKey)) {
      issues.add('API密钥复杂度不足');
      if (level == SecurityLevel.high) level = SecurityLevel.medium;
    }

    if (_isWeakApiKey(apiKey)) {
      issues.add('使用了常见的弱API密钥');
      level = SecurityLevel.low;
    }

    return SecurityValidationResult(
      isValid: issues.isEmpty,
      securityLevel: level,
      issues: issues,
    );
  }

  /// 验证输入数据安全性
  bool validateInputSecurity(String input) {
    if (_containsSqlInjectionPatterns(input)) return false;
    if (_containsXssPatterns(input)) return false;
    if (input.length > 10000) return false;
    return true;
  }

  bool _hasGoodComplexity(String text) {
    final hasUpper = text.contains(RegExp(r'[A-Z]'));
    final hasLower = text.contains(RegExp(r'[a-z]'));
    final hasDigit = text.contains(RegExp(r'[0-9]'));
    final hasSpecial = text.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    return [hasUpper, hasLower, hasDigit, hasSpecial].where((x) => x).length >=
        3;
  }

  bool _isWeakApiKey(String apiKey) {
    final weakPatterns = [
      'test',
      'demo',
      'example',
      '12345',
      'abcde',
      'password'
    ];
    final lowerKey = apiKey.toLowerCase();
    return weakPatterns.any((pattern) => lowerKey.contains(pattern));
  }

  bool _containsSqlInjectionPatterns(String input) {
    final patterns = [
      RegExp(r"('|(\\'))|(;)|(--|#)", caseSensitive: false),
      RegExp(r'\b(SELECT|INSERT|UPDATE|DELETE|DROP|CREATE|ALTER)\b',
          caseSensitive: false),
    ];
    return patterns.any((pattern) => pattern.hasMatch(input));
  }

  bool _containsXssPatterns(String input) {
    final patterns = [
      RegExp(r'<script[^>]*>.*?</script>', caseSensitive: false),
      RegExp(r'javascript:', caseSensitive: false),
      RegExp(r'on\w+\s*=', caseSensitive: false),
    ];
    return patterns.any((pattern) => pattern.hasMatch(input));
  }
}
