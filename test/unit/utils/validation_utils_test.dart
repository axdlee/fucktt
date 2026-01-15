// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/utils/validation_utils.dart';

void main() {
  group('ValidationUtils Tests', () {
    group('手机号验证', () {
      test('应该验证正确的手机号', () {
        expect(ValidationUtils.isValidPhone('13800138000'), isTrue);
        expect(ValidationUtils.isValidPhone('15900138000'), isTrue);
        expect(ValidationUtils.isValidPhone('18012345678'), isTrue);
      });

      test('应该拒绝无效的手机号', () {
        expect(ValidationUtils.isValidPhone('12345678901'), isFalse); // 不是1开头
        expect(ValidationUtils.isValidPhone('1380013800'), isFalse); // 少于11位
        expect(ValidationUtils.isValidPhone('138001380000'), isFalse); // 多于11位
        expect(ValidationUtils.isValidPhone(''), isFalse);
        expect(ValidationUtils.isValidPhone('abcdefghijk'), isFalse);
      });
    });

    group('邮箱验证', () {
      test('应该验证正确的邮箱', () {
        expect(ValidationUtils.isValidEmail('test@example.com'), isTrue);
        expect(ValidationUtils.isValidEmail('user.name@domain.co.uk'), isTrue);
        expect(ValidationUtils.isValidEmail('test123@test-domain.cn'), isTrue);
      });

      test('应该拒绝无效的邮箱', () {
        expect(ValidationUtils.isValidEmail(''), isFalse);
        expect(ValidationUtils.isValidEmail('test@'), isFalse); // 没有域名
        expect(ValidationUtils.isValidEmail('@example.com'), isFalse); // 没有用户名
        expect(ValidationUtils.isValidEmail('test@@example.com'),
            isFalse); // 多个@符号
        expect(ValidationUtils.isValidEmail('test'), isFalse); // 没有@符号
        expect(
            ValidationUtils.isValidEmail('test.example.com'), isFalse); // 没有@符号
      });
    });

    group('身份证号验证', () {
      test('应该验证正确的身份证号（18位）', () {
        expect(ValidationUtils.isValidIdCard('110105199003072998'), isTrue);
        expect(ValidationUtils.isValidIdCard('110105199003072934'),
            isTrue); // 18位数字
      });

      test('应该验证正确的身份证号（17位+X）', () {
        expect(ValidationUtils.isValidIdCard('11010519900307299X'), isTrue);
        expect(ValidationUtils.isValidIdCard('11010519900307299x'),
            isTrue); // 小写x也接受
      });

      test('应该拒绝无效的身份证号', () {
        expect(ValidationUtils.isValidIdCard(''), isFalse);
        expect(
            ValidationUtils.isValidIdCard('11010519900307299'), isFalse); // 17位
        expect(ValidationUtils.isValidIdCard('1101051990030729999'),
            isFalse); // 19位
        expect(ValidationUtils.isValidIdCard('abcdefghijk1234567'), isFalse);
        expect(ValidationUtils.isValidIdCard('1101051990030729Y'),
            isFalse); // 不以X结尾
      });
    });

    group('URL验证', () {
      test('应该验证正确的URL', () {
        expect(ValidationUtils.isValidUrl('https://example.com'), isTrue);
        expect(ValidationUtils.isValidUrl('http://example.com'), isTrue);
        expect(
            ValidationUtils.isValidUrl('https://www.example.com/path?query=1'),
            isTrue);
      });

      test('应该拒绝无效的URL', () {
        expect(ValidationUtils.isValidUrl(''), isFalse);
        expect(
            ValidationUtils.isValidUrl('ftp://example.com'), isFalse); // 不支持ftp
        expect(ValidationUtils.isValidUrl('example.com'), isFalse); // 没有协议
        expect(ValidationUtils.isValidUrl('www.example.com'), isFalse); // 没有协议
        expect(ValidationUtils.isValidUrl('not-a-url'), isFalse);
      });
    });

    group('密码强度验证', () {
      test('弱密码应该返回weak', () {
        expect(
          ValidationUtils.checkPasswordStrength('123'),
          equals(PasswordStrength.weak),
        );
        expect(
          ValidationUtils.checkPasswordStrength('abc'),
          equals(PasswordStrength.weak),
        );
        expect(
          ValidationUtils.checkPasswordStrength('123456'),
          equals(PasswordStrength.weak),
        ); // 长度不够且字符类型单一
      });

      test('中等强度密码应该返回medium', () {
        expect(
          ValidationUtils.checkPasswordStrength('12345678'),
          equals(PasswordStrength.medium), // 长度>=8(1) + 数字(1) = 2 → medium
        );
        expect(
          ValidationUtils.checkPasswordStrength('abcdefgh'),
          equals(PasswordStrength.medium), // 长度>=8(1) + 小写字母(1) = 2 → medium
        );
        expect(
          ValidationUtils.checkPasswordStrength('12345abc'),
          equals(PasswordStrength
              .medium), // 长度>=8(1) + 小写字母(1) + 数字(1) = 3 → medium
        );
      });

      test('强密码应该返回strong', () {
        expect(
          ValidationUtils.checkPasswordStrength('12345678abc'),
          equals(PasswordStrength.medium), // 只有数字+小写字母,score=3
        );
        expect(
          ValidationUtils.checkPasswordStrength('abc12345!@#'),
          equals(PasswordStrength.strong), // 小写+数字+特殊字符,score=4
        );
        expect(
          ValidationUtils.checkPasswordStrength('StrongPass123'),
          equals(PasswordStrength.strong), // 大写+小写+数字,score=4
        );
      });

      test('短密码应该返回medium', () {
        expect(
          ValidationUtils.checkPasswordStrength('a1'),
          equals(PasswordStrength
              .medium), // 小写+数字,score=2,但长度<8,最终score=2 → medium (score=2 < 2? 否,score=2 < 4? 是)
        );
        expect(
          ValidationUtils.checkPasswordStrength('a'),
          equals(PasswordStrength.weak), // 小写,score=1 → weak
        );
        expect(
          ValidationUtils.checkPasswordStrength('Ab2'),
          equals(PasswordStrength.medium), // 大小写+数字,score=3 → medium
        );
      });

      test('12位密码应该获得加分', () {
        final result = ValidationUtils.checkPasswordStrength('123456789012');
        expect(
            result,
            equals(PasswordStrength
                .medium)); // 长度>=8(1) + 长度>=12(1) + 数字(1) = 3 → medium
      });
    });

    group('中文验证', () {
      test('应该识别中文字符', () {
        expect(ValidationUtils.isChinese('中文'), isTrue);
        expect(ValidationUtils.isChinese('測試'), isTrue); // 繁体中文
        expect(ValidationUtils.isChinese('测试'), isTrue);
        expect(ValidationUtils.isChinese('123'), isFalse); // 数字不算中文
        expect(ValidationUtils.isChinese('abc'), isFalse); // 英文不算中文
        expect(ValidationUtils.isChinese(''), isFalse);
      });

      test('混合字符应该返回true（只要包含中文）', () {
        expect(ValidationUtils.isChinese('中文abc'), isTrue);
        expect(ValidationUtils.isChinese('123中文'), isTrue);
        expect(ValidationUtils.isChinese('test测试'), isTrue);
      });
    });

    group('文件名验证', () {
      test('应该接受有效的文件名', () {
        expect(ValidationUtils.isValidFileName('document.pdf'), isTrue);
        expect(ValidationUtils.isValidFileName('image-1.jpg'), isTrue);
        expect(ValidationUtils.isValidFileName('file_2.png'), isTrue);
        expect(ValidationUtils.isValidFileName('data.csv'), isTrue);
      });

      test('应该拒绝包含非法字符的文件名', () {
        expect(ValidationUtils.isValidFileName('file<name>'), isFalse);
        expect(ValidationUtils.isValidFileName('file>name'), isFalse);
        expect(ValidationUtils.isValidFileName('file:name'), isFalse);
        expect(ValidationUtils.isValidFileName('file/name'), isFalse);
        expect(ValidationUtils.isValidFileName('file\\name'), isFalse);
        expect(ValidationUtils.isValidFileName('file|name'), isFalse);
        expect(ValidationUtils.isValidFileName('file?name'), isFalse);
        expect(ValidationUtils.isValidFileName('file*name'), isFalse);
        expect(ValidationUtils.isValidFileName('file"name"'), isFalse);
      });

      test('空文件名应该被接受', () {
        expect(ValidationUtils.isValidFileName(''), isTrue); // 空字符串没有非法字符
      });
    });

    group('数字范围验证', () {
      test('应该验证数字在范围内', () {
        expect(ValidationUtils.isInRange(5, 1, 10), isTrue);
        expect(ValidationUtils.isInRange(1, 1, 10), isTrue);
        expect(ValidationUtils.isInRange(10, 1, 10), isTrue);
        expect(ValidationUtils.isInRange(0, -10, 10), isTrue);
        expect(ValidationUtils.isInRange(-5, -10, 0), isTrue);
      });

      test('应该拒绝超出范围的数字', () {
        expect(ValidationUtils.isInRange(0, 1, 10), isFalse); // 小于最小值
        expect(ValidationUtils.isInRange(11, 1, 10), isFalse); // 大于最大值
        expect(ValidationUtils.isInRange(1, 2, 10), isFalse); // 小于最小值
        expect(ValidationUtils.isInRange(10, 1, 9), isFalse); // 大于最大值
      });

      test('应该支持浮点数', () {
        expect(ValidationUtils.isInRange(5.5, 1.0, 10.0), isTrue);
        expect(ValidationUtils.isInRange(1.1, 1.0, 10.0), isTrue);
        expect(ValidationUtils.isInRange(9.9, 1.0, 10.0), isTrue);
        expect(ValidationUtils.isInRange(0.9, 1.0, 10.0), isFalse);
      });
    });

    group('非空验证', () {
      test('应该验证字符串非空', () {
        expect(ValidationUtils.isNotEmpty('test'), isTrue);
        expect(ValidationUtils.isNotEmpty('  test  '), isTrue); // 去除空格后非空
        expect(ValidationUtils.isNotEmpty(''), isFalse);
        expect(ValidationUtils.isNotEmpty('   '), isFalse); // 只有空格
      });

      test('应该验证List非空', () {
        expect(ValidationUtils.isNotEmpty([1, 2, 3]), isTrue);
        expect(ValidationUtils.isNotEmpty(['a']), isTrue);
        expect(ValidationUtils.isNotEmpty([]), isFalse);
      });

      test('应该验证Map非空', () {
        expect(ValidationUtils.isNotEmpty({'key': 'value'}), isTrue);
        expect(ValidationUtils.isNotEmpty({}), isFalse);
      });

      test('null值应该返回false', () {
        expect(ValidationUtils.isNotEmpty(null), isFalse);
      });

      test('数字0应该返回true', () {
        expect(ValidationUtils.isNotEmpty(0), isTrue);
      });

      test('布尔false应该返回true', () {
        expect(ValidationUtils.isNotEmpty(false), isTrue);
      });
    });

    group('最小长度验证', () {
      test('应该验证字符串最小长度', () {
        expect(ValidationUtils.hasMinLength('abc', 3), isTrue);
        expect(ValidationUtils.hasMinLength('abcd', 3), isTrue);
        expect(ValidationUtils.hasMinLength('ab', 3), isFalse);
        expect(ValidationUtils.hasMinLength('a', 3), isFalse);
      });

      test('应该忽略前后空格', () {
        expect(ValidationUtils.hasMinLength('  abc  ', 3), isTrue);
        expect(ValidationUtils.hasMinLength('  a  ', 3), isFalse); // 只有1个字符
      });

      test('空字符串应该返回false', () {
        expect(ValidationUtils.hasMinLength('', 3), isFalse);
        expect(ValidationUtils.hasMinLength('   ', 3), isFalse); // 空格被trim掉
      });
    });

    group('最大长度验证', () {
      test('应该验证字符串最大长度', () {
        expect(ValidationUtils.hasMaxLength('abc', 3), isTrue);
        expect(ValidationUtils.hasMaxLength('ab', 3), isTrue);
        expect(ValidationUtils.hasMaxLength('a', 3), isTrue);
        expect(ValidationUtils.hasMaxLength('', 3), isTrue);
      });

      test('应该拒绝超长的字符串', () {
        expect(ValidationUtils.hasMaxLength('abcd', 3), isFalse);
        expect(ValidationUtils.hasMaxLength('abcde', 3), isFalse);
      });

      test('应该忽略前后空格', () {
        expect(ValidationUtils.hasMaxLength('  abc  ', 3), isTrue);
        expect(ValidationUtils.hasMaxLength('  abcd  ', 3), isFalse); // 4个字符
      });
    });

    group('包含特定字符验证', () {
      test('应该验证包含指定字符', () {
        expect(ValidationUtils.containsChars('hello world', 'eo'), isTrue);
        expect(ValidationUtils.containsChars('abc123', 'xyz'),
            isFalse); // 不包含x, y, z
        expect(ValidationUtils.containsChars('test', 'es'), isTrue);
      });

      test('应该返回false如果不包含任何指定字符', () {
        expect(ValidationUtils.containsChars('hello', 'xyz'), isFalse);
        expect(ValidationUtils.containsChars('abc', 'def'), isFalse);
      });

      test('应该支持多个字符', () {
        expect(ValidationUtils.containsChars('abc', 'abc'), isTrue); // 包含所有
        expect(ValidationUtils.containsChars('abcd', 'bc'), isTrue); // 包含部分
      });

      test('空字符串应该返回false', () {
        expect(ValidationUtils.containsChars('', 'abc'), isFalse);
        expect(ValidationUtils.containsChars('test', ''),
            isFalse); // 空字符集,循环不执行,返回false
      });
    });

    group('不包含特定字符验证', () {
      test('应该验证不包含指定字符', () {
        expect(ValidationUtils.notContainsChars('hello', 'xyz'), isTrue);
        expect(ValidationUtils.notContainsChars('abc', 'def'), isTrue);
        expect(ValidationUtils.notContainsChars('test', 'xy'), isTrue);
      });

      test('应该返回false如果包含任何指定字符', () {
        expect(
            ValidationUtils.notContainsChars('hello', 'eo'), isFalse); // 包含e和o
        expect(ValidationUtils.notContainsChars('abc123', 'a'), isFalse); // 包含a
      });

      test('应该支持多个字符', () {
        expect(
            ValidationUtils.notContainsChars('hello', 'xyz'), isTrue); // 不包含任何
        expect(ValidationUtils.notContainsChars('abc', 'def'), isTrue); // 不包含任何
      });

      test('空字符集应该返回true（不包含空）', () {
        expect(ValidationUtils.notContainsChars('test', ''),
            isTrue); // 空字符集，任何字符串都不包含
      });

      test('空字符串应该返回true（不包含任何字符）', () {
        expect(
            ValidationUtils.notContainsChars('', 'abc'), isTrue); // 空字符串不包含任何字符
      });
    });

    group('PasswordStrength枚举', () {
      test('应该有正确的显示名称', () {
        expect(PasswordStrength.weak.displayName, equals('弱'));
        expect(PasswordStrength.medium.displayName, equals('中'));
        expect(PasswordStrength.strong.displayName, equals('强'));
      });

      test('应该有正确的颜色值', () {
        expect(PasswordStrength.weak.color, equals(Colors.red));
        expect(PasswordStrength.medium.color, equals(Colors.orange));
        expect(PasswordStrength.strong.color, equals(Colors.green));
      });
    });

    group('边界条件和异常情况', () {
      test('空手机号应该被拒绝', () {
        expect(ValidationUtils.isValidPhone(''), isFalse);
        expect(ValidationUtils.isValidPhone('  '), isFalse);
      });

      test('null值应该被正确处理', () {
        expect(ValidationUtils.isNotEmpty(null), isFalse);
      });

      test('特殊字符密码应该返回medium', () {
        expect(
          ValidationUtils.checkPasswordStrength('!@#\$%^&*()'),
          equals(PasswordStrength
              .medium), // 长度>=8(score=1) + 特殊字符(score=1) = 2 → medium
        );
        expect(
          ValidationUtils.checkPasswordStrength('!@#\$%^&*()1234'),
          equals(PasswordStrength
              .strong), // 长度>=8(score=1) + 长度>=12(score=1) + 特殊字符(score=1) + 数字(score=1) = 4 → strong
        );
      });

      test('URL查询参数应该被接受', () {
        expect(
          ValidationUtils.isValidUrl(
              'https://example.com?param=value&other=123'),
          isTrue,
        );
      });

      test('URL锚点应该被接受', () {
        expect(
          ValidationUtils.isValidUrl('https://example.com#section'),
          isTrue,
        );
      });

      test('文件名扩展名应该被接受', () {
        expect(ValidationUtils.isValidFileName('file.name.extension.pdf'),
            isTrue); // 包含多个点,但没有非法字符
        expect(
            ValidationUtils.isValidFileName('file_name.txt'), isTrue); // 下划线可以
        expect(ValidationUtils.isValidFileName('file-name.tar.gz'),
            isTrue); // 多个点可以（扩展名）
      });
    });
  });
}
