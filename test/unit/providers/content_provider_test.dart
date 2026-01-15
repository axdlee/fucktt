// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
// ignore_for_file: invalid_use_of_protected_member
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/providers/content_provider.dart';
import 'package:value_filter/models/content_state.dart';

void main() {
  group('ContentProvider 基础功能', () {
    late ContentProvider provider;

    setUp(() {
      provider = ContentProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('应该正确初始化', () {
      // Assert
      expect(provider.id, equals('content_provider'));
      expect(provider.isInitialized, isFalse);
      expect(provider.isAnalyzing, isFalse);
      expect(provider.analysisHistory, isEmpty);
      expect(provider.recentBehaviors, isEmpty);
    });
  });

  group('ContentProvider Getter测试', () {
    late ContentProvider provider;

    setUp(() {
      provider = ContentProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('analysisHistory应该返回分析历史', () {
      expect(provider.analysisHistory, isA<List>());
    });

    test('recentBehaviors应该返回最近行为', () {
      expect(provider.recentBehaviors, isA<List>());
    });

    test('isAnalyzing应该返回分析状态', () {
      expect(provider.isAnalyzing, isA<bool>());
    });

    test('totalAnalyzed应该返回总分析数', () {
      expect(provider.totalAnalyzed, isA<int>());
    });

    test('totalBlocked应该返回总屏蔽数', () {
      expect(provider.totalBlocked, isA<int>());
    });

    test('totalWarned应该返回总警告数', () {
      expect(provider.totalWarned, isA<int>());
    });

    test('filterEfficiency应该返回过滤效率', () {
      expect(provider.filterEfficiency, isA<double>());
    });

    test('categoryStats应该返回分类统计', () {
      expect(provider.categoryStats, isA<Map>());
    });
  });

  group('ContentProvider 状态管理', () {
    late ContentProvider provider;

    setUp(() {
      provider = ContentProvider();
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
      provider.updateData(const ContentState());

      // Assert
      expect(notificationCount, greaterThan(0));
    });
  });

  group('ContentProvider 生命周期管理', () {
    late ContentProvider provider;

    setUp(() {
      provider = ContentProvider();
    });

    test('dispose后不应该触发操作', () {
      // Arrange
      provider.dispose();

      // Act & Assert
      expect(() => provider.setLoading(true), throwsStateError);
      expect(() => provider.setError('错误'), throwsStateError);
      expect(() => provider.updateData(const ContentState()), throwsStateError);
    });

    test('dispose后应该移除监听器', () {
      // Arrange
      provider.dispose();

      // Assert
      expect(provider.hasListeners, isFalse);
    });
  });

  group('ContentProvider 快照功能', () {
    late ContentProvider provider;

    setUp(() {
      provider = ContentProvider();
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

  group('ContentProvider 错误处理', () {
    late ContentProvider provider;

    setUp(() {
      provider = ContentProvider();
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

  group('ContentProvider ID管理', () {
    late ContentProvider provider;

    setUp(() {
      provider = ContentProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('ID应该符合格式', () {
      // Assert
      expect(provider.id, equals('content_provider'));
    });
  });

  group('ContentProvider 并发和边界条件', () {
    late ContentProvider provider;

    setUp(() {
      provider = ContentProvider();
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

  group('ContentProvider 初始化测试', () {
    late ContentProvider provider;

    setUp(() {
      provider = ContentProvider();
    });

    tearDown(() {
      provider.dispose();
    });

    test('初始状态isInitialized为false', () async {
      // Arrange - initialize需要完整的服务初始化，这里只测试基本状态
      // 实际的initialize测试需要集成测试环境

      // Assert - 初始状态isInitialized为false
      expect(provider.isInitialized, isFalse);
    });
  });
}
