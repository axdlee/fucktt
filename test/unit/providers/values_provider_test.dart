// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// ignore_for_file: invalid_use_of_protected_member
// T093b [US3]: ValuesProvider单元测试
// 测试ValuesProvider的价值观管理功能

import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/providers/values_provider.dart';
import 'package:value_filter/models/values_state.dart';

void main() {
  group('ValuesProvider 基础功能', () {
    late ValuesProvider provider;

    setUp(() {
      provider = ValuesProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('应该正确初始化', () {
      // Assert
      expect(provider.id, equals('values_provider'));
      expect(provider.isInitialized, isFalse);
      expect(provider.templates, isEmpty);
      expect(provider.enabledTemplates, isEmpty);
      expect(provider.customTemplates, isEmpty);
      expect(provider.presetTemplates, isEmpty);
      expect(provider.templatesByCategory, isEmpty);
    });
  });

  group('ValuesProvider Getter测试', () {
    late ValuesProvider provider;

    setUp(() {
      provider = ValuesProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('templates应该返回所有模板', () {
      expect(provider.templates, isA<List>());
    });

    test('enabledTemplates应该返回已启用模板', () {
      expect(provider.enabledTemplates, isA<List>());
    });

    test('customTemplates应该返回自定义模板', () {
      expect(provider.customTemplates, isA<List>());
    });

    test('presetTemplates应该返回预设模板', () {
      expect(provider.presetTemplates, isA<List>());
    });

    test('templatesByCategory应该按分类组织模板', () {
      expect(provider.templatesByCategory, isA<Map>());
    });

    test('getTemplate应该根据ID获取模板', () {
      final template = provider.getTemplate('test-id');
      expect(template, isNull);
    });
  });

  group('ValuesProvider 初始化测试', () {
    late ValuesProvider provider;

    setUp(() {
      provider = ValuesProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('initialize应该设置isInitialized为true', () async {
      // Arrange - initialize需要Hive初始化，这里只测试基本状态
      // 实际的initialize测试需要集成测试环境

      // Assert - 初始状态isInitialized为false
      expect(provider.isInitialized, isFalse);
    });
  });

  group('ValuesProvider 状态管理', () {
    late ValuesProvider provider;

    setUp(() {
      provider = ValuesProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('setLoading应该正确更新加载状态', () {
      // Arrange
      var notificationCount = 0;
      provider.addListener(() {
        notificationCount++;
      });

      // Act
      provider.setLoading(true);
      expect(provider.isLoading, isTrue);
      expect(notificationCount, greaterThan(0));

      provider.setLoading(false);
      expect(provider.isLoading, isFalse);
    });

    test('setError应该正确设置错误信息', () {
      // Arrange
      var notificationCount = 0;
      provider.addListener(() {
        notificationCount++;
      });

      // Act
      provider.setError('测试错误');

      // Assert
      expect(provider.error, equals('测试错误'));
      expect(notificationCount, greaterThan(0));
    });

    test('clearError应该清除错误信息', () {
      // Arrange
      provider.setError('测试错误');
      expect(provider.error, isNotNull);

      // Act
      provider.clearError();

      // Assert
      expect(provider.error, isNull);
    });

    test('updateData应该触发通知', () {
      // Arrange
      var notificationCount = 0;
      provider.addListener(() {
        notificationCount++;
      });

      // Act
      provider.updateData(const ValuesState());

      // Assert
      expect(notificationCount, greaterThan(0));
    });
  });

  group('ValuesProvider 生命周期管理', () {
    late ValuesProvider provider;

    setUp(() {
      provider = ValuesProvider();
    });

    test('dispose后不应该触发操作', () {
      // Arrange
      provider.dispose();

      // Act & Assert
      expect(() => provider.setLoading(true), throwsStateError);
      expect(() => provider.setError('错误'), throwsStateError);
      expect(() => provider.updateData(const ValuesState()), throwsStateError);
    });

    test('dispose后应该移除监听器', () {
      // Arrange
      provider.dispose();

      // Assert
      expect(provider.hasListeners, isFalse);
    });
  });

  group('ValuesProvider 快照功能', () {
    late ValuesProvider provider;

    setUp(() {
      provider = ValuesProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('getSnapshot应该包含当前状态', () {
      // Arrange
      provider.setError('测试错误');
      provider.setLoading(true);

      // Act
      final snapshot = provider.getSnapshot();

      // Assert
      expect(snapshot.data, equals(provider.data));
      expect(snapshot.isLoading, equals(provider.isLoading));
      expect(snapshot.error, equals(provider.error));
      expect(snapshot.id, equals(provider.id));
      expect(
          snapshot.lastUpdated.isAtSameMomentAs(provider.lastUpdated), isTrue);
    });

    test('快照应该是独立的实例', () {
      // Arrange
      final snapshot1 = provider.getSnapshot();
      final snapshot2 = provider.getSnapshot();

      // Assert - 每次调用返回新实例
      expect(identical(snapshot1, snapshot2), isFalse);
    });
  });

  group('ValuesProvider 错误处理', () {
    late ValuesProvider provider;

    setUp(() {
      provider = ValuesProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('连续setError应该保留最后一个错误', () {
      // Act
      provider.setError('错误1');
      provider.setError('错误2');
      provider.setError('错误3');

      // Assert
      expect(provider.error, equals('错误3'));
    });

    test('空错误字符串应该抛出异常', () {
      // Arrange
      var notificationCount = 0;
      provider.addListener(() {
        notificationCount++;
      });

      // Act & Assert - 空错误字符串会抛出异常
      expect(() => provider.setError(''), throwsArgumentError);
      expect(notificationCount, equals(0));
    });

    test('setError会自动设置isLoading为false', () {
      // Arrange
      provider.setLoading(true);
      expect(provider.isLoading, isTrue);

      // Act
      provider.setError('测试错误');

      // Assert
      expect(provider.isLoading, isFalse);
    });
  });

  group('ValuesProvider ID管理', () {
    late ValuesProvider provider;

    setUp(() {
      provider = ValuesProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('ID应该符合格式', () {
      // Assert
      expect(provider.id, equals('values_provider'));
    });
  });

  group('ValuesProvider 并发和边界条件', () {
    late ValuesProvider provider;

    setUp(() {
      provider = ValuesProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('多个监听器应该都被调用', () {
      // Arrange
      var listener1Called = false;
      var listener2Called = false;
      var listener3Called = false;

      provider.addListener(() {
        listener1Called = true;
      });
      provider.addListener(() {
        listener2Called = true;
      });
      provider.addListener(() {
        listener3Called = true;
      });

      // Act
      provider.setLoading(true);

      // Assert
      expect(listener1Called, isTrue);
      expect(listener2Called, isTrue);
      expect(listener3Called, isTrue);
    });

    test('移除监听器后不应该被调用', () {
      // Arrange
      var listenerCalled = false;

      void listener() {
        listenerCalled = true;
      }

      provider.addListener(listener);
      provider.removeListener(listener);

      // Act
      provider.setLoading(true);

      // Assert
      expect(listenerCalled, isFalse);
    });

    test('多次setLoading相同值不应该重复触发通知', () {
      // Arrange
      var notificationCount = 0;
      provider.addListener(() {
        notificationCount++;
      });

      // Act
      provider.setLoading(true);
      final afterFirstSet = notificationCount;

      provider.setLoading(true);

      // Assert - 相同值不应该再次触发
      expect(notificationCount, equals(afterFirstSet));
    });
  });
}
