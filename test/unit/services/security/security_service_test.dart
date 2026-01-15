// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/services/security/security_service.dart';
import 'package:value_filter/abstract/i_security_service.dart';
import '../../test_helper.dart';

/// T083: SecurityService 单元测试
///
/// 测试覆盖率目标：>90%
void main() {
  late SecurityService service;

  setUpAll(() async {
    // 设置测试环境
    await TestHelper.setUpTestEnvironment();

    // 初始化服务
    service = SecurityService.instance;
    await service.initialize();
  });

  tearDownAll(() async {
    // 清理测试环境
    await TestHelper.tearDownTestEnvironment();
  });

  group('SecurityService - 基础功能', () {
    test('应该正确初始化', () {
      expect(service.encryptKey, isNotEmpty);
      expect(service.keyRotationDays, 90);
      expect(service.enableKeyRotation, true);
    });
  });

  group('SecurityService - 加密解密', () {
    test('应该成功加密和解密', () {
      const plaintext = 'Hello, World!';

      final ciphertext = service.encrypt(plaintext);
      expect(ciphertext, isNotEmpty);
      expect(ciphertext, isNot(equals(plaintext)));

      final decrypted = service.decrypt(ciphertext);
      expect(decrypted, plaintext);
    });

    test('应该支持中文加密解密', () {
      const plaintext = '你好，世界！';

      final ciphertext = service.encrypt(plaintext);
      final decrypted = service.decrypt(ciphertext);

      expect(decrypted, plaintext);
    });

    test('应该支持自定义密钥加密解密', () {
      const plaintext = 'Secret message';
      final customKey = service.generateKey();

      final ciphertext = service.encrypt(plaintext, key: customKey);
      final decrypted = service.decrypt(ciphertext, key: customKey);

      expect(decrypted, plaintext);
    });

    test('应该在明文为空时抛出异常', () {
      expect(
        () => service.encrypt(''),
        throwsArgumentError,
      );
    });

    test('应该在密文为空时抛出异常', () {
      expect(
        () => service.decrypt(''),
        throwsArgumentError,
      );
    });

    test('应该在解密失败时抛出SecurityException', () {
      expect(
        () => service.decrypt('invalid_ciphertext'),
        throwsA(isA<SecurityException>()),
      );
    });

    test('应该在使用错误密钥解密时失败', () {
      const plaintext = 'Secret';
      final key1 = service.generateKey();
      final key2 = service.generateKey();

      final ciphertext = service.encrypt(plaintext, key: key1);

      expect(
        () => service.decrypt(ciphertext, key: key2),
        throwsA(isA<SecurityException>()),
      );
    });
  });

  group('SecurityService - 脱敏', () {
    test('应该脱敏邮箱地址', () {
      const data = 'Contact: test@example.com';

      final masked = service.maskSensitive(data);

      expect(masked, contains('t****m'));
      expect(masked, isNot(contains('test@example.com')));
    });

    test('应该脱敏电话号码', () {
      const data = 'Phone: 123-456-7890';

      final masked = service.maskSensitive(data);

      expect(masked, contains('****'));
    });

    test('应该脱敏信用卡号', () {
      const data = 'Card: 1234567890123456';

      final masked = service.maskSensitive(data);

      expect(masked, contains('****'));
    });

    test('应该支持自定义脱敏模式', () {
      const data = 'ID: 12345';
      final patterns = [r'\d{5}'];

      final masked = service.maskSensitive(data, patterns: patterns);

      expect(masked, contains('****'));
    });

    test('应该在数据为空时抛出异常', () {
      expect(
        () => service.maskSensitive(''),
        throwsArgumentError,
      );
    });

    test('应该处理短字符串脱敏', () {
      const data = 'Email: test@example.co';

      final masked = service.maskSensitive(data);

      expect(masked, contains('****'));
    });
  });

  group('SecurityService - API密钥验证', () {
    test('应该验证有效的API密钥', () {
      final validKey = service.generateKey(); // 44 chars base64

      final result = service.validateApiKey(validKey);

      expect(result.isValid, true);
      expect(result.errors, isEmpty);
      expect(result.metadata?['strength'], isNotNull);
    });

    test('应该拒绝太短的密钥', () {
      const shortKey = 'tooshort';

      final result = service.validateApiKey(shortKey);

      expect(result.isValid, false);
      expect(result.errors, isNotEmpty);
      expect(result.errors.first, contains('too short'));
    });

    test('应该对中等长度密钥发出警告', () {
      // 生成35字符的密钥（大于32，小于48）
      final mediumKey = 'a' * 35;

      final result = service.validateApiKey(mediumKey);

      expect(result.warnings, isNotEmpty);
      expect(result.warnings.first, contains('below recommended length'));
    });

    test('应该拒绝包含无效字符的密钥', () {
      final invalidKey = 'a' * 32 + '!@#\$%';

      final result = service.validateApiKey(invalidKey);

      expect(result.isValid, false);
      expect(result.errors.any((e) => e.contains('invalid characters')), true);
    });

    test('应该在密钥为空时抛出异常', () {
      expect(
        () => service.validateApiKey(''),
        throwsArgumentError,
      );
    });

    test('应该检测低熵密钥', () {
      final lowEntropyKey = 'a' * 48;

      final result = service.validateApiKey(lowEntropyKey);

      expect(result.warnings.any((w) => w.contains('low entropy')), true);
    });

    test('应该返回密钥强度元数据', () {
      final strongKey = service.generateKey();

      final result = service.validateApiKey(strongKey);

      expect(result.metadata?['strength'], isA<ApiKeyStrength>());
      expect(result.metadata?['uniqueChars'], isA<int>());
    });
  });

  group('SecurityService - 输入验证', () {
    test('应该验证匹配规则的输入', () {
      const input = 'test123';
      const rule = ValidationRule(
        name: 'username',
        pattern: r'^[a-z0-9]+$',
      );

      final result = service.validateInput(input, rule);

      expect(result.isValid, true);
      expect(result.errors, isEmpty);
    });

    test('应该拒绝不匹配规则的输入', () {
      const input = 'test@123';
      const rule = ValidationRule(
        name: 'username',
        pattern: r'^[a-z0-9]+$',
        errorMessage: 'Username can only contain letters and numbers',
      );

      final result = service.validateInput(input, rule);

      expect(result.isValid, false);
      expect(result.errors, isNotEmpty);
      expect(result.errors.first, contains('letters and numbers'));
    });

    test('应该验证长度限制', () {
      const input = 'ab';
      const rule = ValidationRule(
        name: 'password',
        pattern: r'^.*$',
        minLength: 8,
        maxLength: 20,
      );

      final result = service.validateInput(input, rule);

      expect(result.isValid, false);
      expect(result.errors.any((e) => e.contains('too short')), true);
    });

    test('应该验证最大长度', () {
      final input = 'a' * 25;
      const rule = ValidationRule(
        name: 'password',
        pattern: r'^.*$',
        minLength: 8,
        maxLength: 20,
      );

      final result = service.validateInput(input, rule);

      expect(result.isValid, false);
      expect(result.errors.any((e) => e.contains('too long')), true);
    });

    test('应该在输入为空时抛出异常', () {
      const rule = ValidationRule(
        name: 'test',
        pattern: r'^.*$',
      );

      expect(
        () => service.validateInput('', rule),
        throwsArgumentError,
      );
    });

    test('应该在规则模式为空时抛出异常', () {
      const input = 'test';
      const rule = ValidationRule(
        name: 'test',
        pattern: '',
      );

      expect(
        () => service.validateInput(input, rule),
        throwsArgumentError,
      );
    });
  });

  group('SecurityService - 密钥管理', () {
    test('应该生成随机密钥', () {
      final key1 = service.generateKey();
      final key2 = service.generateKey();

      expect(key1, isNotEmpty);
      expect(key2, isNotEmpty);
      expect(key1, isNot(equals(key2)));
    });

    test('应该验证有效的密钥格式', () {
      final validKey = service.generateKey();

      final isValid = service.validateKeyFormat(validKey);

      expect(isValid, true);
    });

    test('应该拒绝无效的密钥格式', () {
      const invalidKey = 'not-a-valid-base64!!!';

      final isValid = service.validateKeyFormat(invalidKey);

      expect(isValid, false);
    });

    test('应该在密钥为空时抛出异常', () {
      expect(
        () => service.validateKeyFormat(''),
        throwsArgumentError,
      );
    });

    test('应该轮换密钥', () async {
      final oldKey = service.encryptKey;

      await service.rotateKey();

      final newKey = service.encryptKey;
      expect(newKey, isNot(equals(oldKey)));
    });
  });

  group('SecurityService - 审计', () {
    test('应该记录审计操作', () async {
      await service.auditOperation('test_action', {
        'key': 'value',
      });

      // 审计应该成功完成而不抛出异常
    });

    test('应该在action为空时抛出异常', () {
      expect(
        () => service.auditOperation('', null),
        throwsArgumentError,
      );
    });

    test('应该支持无上下文的审计', () async {
      await service.auditOperation('simple_action', null);

      // 审计应该成功完成
    });
  });

  group('SecurityService - 哈希', () {
    test('应该生成SHA-256哈希', () {
      const data = 'test data';

      final hash = service.generateHash(data);

      expect(hash, isNotEmpty);
      expect(hash.length, 64); // SHA-256 产生64个十六进制字符
    });

    test('应该为相同输入生成相同哈希', () {
      const data = 'test data';

      final hash1 = service.generateHash(data);
      final hash2 = service.generateHash(data);

      expect(hash1, equals(hash2));
    });

    test('应该为不同输入生成不同哈希', () {
      const data1 = 'test data 1';
      const data2 = 'test data 2';

      final hash1 = service.generateHash(data1);
      final hash2 = service.generateHash(data2);

      expect(hash1, isNot(equals(hash2)));
    });
  });
}
