// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/utils/app_constants.dart';

void main() {
  group('TimeConstants', () {
    test('应该有正确的时间单位转换', () {
      expect(TimeConstants.millisecond, equals(1));
      expect(TimeConstants.second, equals(1000));
      expect(TimeConstants.minute, equals(60000)); // 60 * 1000
      expect(TimeConstants.hour, equals(3600000)); // 60 * 60 * 1000
      expect(TimeConstants.day, equals(86400000)); // 24 * 60 * 60 * 1000
    });

    test('应该有正确的时间倍数关系', () {
      expect(TimeConstants.minute, equals(60 * TimeConstants.second));
      expect(TimeConstants.hour, equals(60 * TimeConstants.minute));
      expect(TimeConstants.day, equals(24 * TimeConstants.hour));
    });
  });

  group('StorageConstants', () {
    test('应该有正确的Box名称', () {
      expect(StorageConstants.userConfigBox, equals('user_config'));
      expect(StorageConstants.aiProviderBox, equals('ai_provider'));
      expect(StorageConstants.valueTemplateBox, equals('value_template'));
      expect(StorageConstants.promptTemplateBox, equals('prompt_template'));
      expect(StorageConstants.behaviorLogBox, equals('behavior_log'));
    });

    test('应该有合理的缓存限制', () {
      expect(StorageConstants.maxCacheSize, equals(50 * 1024 * 1024)); // 50MB
      expect(StorageConstants.maxBackupFiles, equals(10));
    });
  });

  group('NetworkConstants', () {
    test('应该有正确的超时配置', () {
      expect(
          NetworkConstants.connectTimeout, equals(15 * TimeConstants.second));
      expect(
          NetworkConstants.receiveTimeout, equals(30 * TimeConstants.second));
      expect(NetworkConstants.sendTimeout, equals(15 * TimeConstants.second));
    });

    test('应该有正确的重试配置', () {
      expect(NetworkConstants.maxRetries, equals(3));
      expect(NetworkConstants.retryDelay, equals(1000)); // 1秒
    });
  });

  group('OcrConstants', () {
    test('应该有正确的图像尺寸限制', () {
      expect(OcrConstants.maxImageWidth, equals(1024));
      expect(OcrConstants.maxImageHeight, equals(1024));
    });

    test('应该有正确的置信度阈值', () {
      expect(OcrConstants.minConfidence, equals(0.7));
    });

    test('应该有正确的默认语言', () {
      expect(OcrConstants.defaultLanguage, equals('zh'));
    });

    test('应该有支持的语言列表', () {
      expect(OcrConstants.supportedLanguages, contains('zh'));
      expect(OcrConstants.supportedLanguages, contains('en'));
      expect(OcrConstants.supportedLanguages, contains('ja'));
      expect(OcrConstants.supportedLanguages, contains('ko'));
      expect(OcrConstants.supportedLanguages.length, equals(4));
    });
  });

  group('AnimationConstants', () {
    test('应该有正确的动画时长', () {
      expect(AnimationConstants.short.inMilliseconds, equals(200));
      expect(AnimationConstants.medium.inMilliseconds, equals(300));
      expect(AnimationConstants.long.inMilliseconds, equals(500));
    });

    test('应该有正确的动画曲线', () {
      expect(AnimationConstants.easeInOut, equals(Curves.easeInOut));
      expect(AnimationConstants.easeOut, equals(Curves.easeOut));
      expect(AnimationConstants.bounce, equals(Curves.bounceOut));
    });
  });

  group('TextConstants', () {
    test('应该有正确的文本长度限制', () {
      expect(TextConstants.maxTitleLength, equals(100));
      expect(TextConstants.maxContentLength, equals(10000));
      expect(TextConstants.maxCommentLength, equals(500));
    });

    test('应该有正确的常用文本', () {
      expect(TextConstants.emptyText, equals(''));
      expect(TextConstants.loadingText, equals('加载中...'));
      expect(TextConstants.errorText, equals('出现错误'));
      expect(TextConstants.noDataText, equals('暂无数据'));
    });
  });

  group('ColorConstants', () {
    test('应该有正确的颜色值', () {
      expect(ColorConstants.primaryValue, equals(0xFF1976D2));
      expect(ColorConstants.accentValue, equals(0xFF2196F3));
      expect(ColorConstants.backgroundValue, equals(0xFFFAFAFA));
      expect(ColorConstants.surfaceValue, equals(0xFFFFFFFF));
      expect(ColorConstants.successValue, equals(0xFF4CAF50));
      expect(ColorConstants.warningValue, equals(0xFFFF9800));
      expect(ColorConstants.errorValue, equals(0xFFF44336));
    });
  });

  group('SpacingConstants', () {
    test('应该有正确的间距值', () {
      expect(SpacingConstants.xs, equals(4.0));
      expect(SpacingConstants.s, equals(8.0));
      expect(SpacingConstants.m, equals(16.0));
      expect(SpacingConstants.l, equals(24.0));
      expect(SpacingConstants.xl, equals(32.0));
      expect(SpacingConstants.xxl, equals(48.0));
    });

    test('间距应该是递增的', () {
      expect(SpacingConstants.s > SpacingConstants.xs, isTrue);
      expect(SpacingConstants.m > SpacingConstants.s, isTrue);
      expect(SpacingConstants.l > SpacingConstants.m, isTrue);
      expect(SpacingConstants.xl > SpacingConstants.l, isTrue);
      expect(SpacingConstants.xxl > SpacingConstants.xl, isTrue);
    });
  });

  group('BorderRadiusConstants', () {
    test('应该有正确的圆角值', () {
      expect(BorderRadiusConstants.small, equals(4.0));
      expect(BorderRadiusConstants.medium, equals(8.0));
      expect(BorderRadiusConstants.large, equals(12.0));
      expect(BorderRadiusConstants.extraLarge, equals(16.0));
    });

    test('圆角值应该是递增的', () {
      expect(
          BorderRadiusConstants.medium > BorderRadiusConstants.small, isTrue);
      expect(
          BorderRadiusConstants.large > BorderRadiusConstants.medium, isTrue);
      expect(BorderRadiusConstants.extraLarge > BorderRadiusConstants.large,
          isTrue);
    });
  });

  group('ElevationConstants', () {
    test('应该有正确的阴影值', () {
      expect(ElevationConstants.none, equals(0.0));
      expect(ElevationConstants.small, equals(1.0));
      expect(ElevationConstants.medium, equals(4.0));
      expect(ElevationConstants.large, equals(8.0));
      expect(ElevationConstants.extraLarge, equals(16.0));
    });

    test('阴影值应该是递增的', () {
      expect(ElevationConstants.small > ElevationConstants.none, isTrue);
      expect(ElevationConstants.medium > ElevationConstants.small, isTrue);
      expect(ElevationConstants.large > ElevationConstants.medium, isTrue);
      expect(ElevationConstants.extraLarge > ElevationConstants.large, isTrue);
    });
  });

  group('边界条件和验证', () {
    test('所有常量类都应该非空', () {
      expect(TimeConstants.millisecond, isNotNull);
      expect(StorageConstants.userConfigBox, isNotNull);
      expect(NetworkConstants.connectTimeout, isNotNull);
      expect(OcrConstants.maxImageWidth, isNotNull);
      expect(AnimationConstants.short, isNotNull);
      expect(TextConstants.emptyText, isNotNull);
      expect(ColorConstants.primaryValue, isNotNull);
      expect(SpacingConstants.m, isNotNull);
      expect(BorderRadiusConstants.medium, isNotNull);
      expect(ElevationConstants.medium, isNotNull);
    });

    test('数值常量应该是正数', () {
      expect(TimeConstants.second, greaterThan(0));
      expect(StorageConstants.maxCacheSize, greaterThan(0));
      expect(NetworkConstants.maxRetries, greaterThan(0));
      expect(OcrConstants.maxImageWidth, greaterThan(0));
      expect(OcrConstants.minConfidence, greaterThan(0));
      expect(TextConstants.maxTitleLength, greaterThan(0));
      expect(SpacingConstants.m, greaterThan(0));
      expect(BorderRadiusConstants.medium, greaterThan(0));
      expect(ElevationConstants.medium, greaterThan(0));
    });

    test('文本长度限制应该是合理的', () {
      expect(TextConstants.maxCommentLength,
          lessThan(TextConstants.maxContentLength));
      expect(TextConstants.maxTitleLength,
          lessThan(TextConstants.maxContentLength));
    });
  });
}
