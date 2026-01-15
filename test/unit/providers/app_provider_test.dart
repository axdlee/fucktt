// ignore_for_file: prefer_const_declarations
// T093a [US3]: AppProvider单元测试
// 测试AppProvider的应用状态管理功能

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/providers/app_provider.dart';
import 'package:value_filter/models/app_state.dart';

void main() {
  // 确保Flutter binding已初始化
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppProvider 基础功能', () {
    test('应该正确初始化ID', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.id, equals('app_provider'));

      provider.dispose();
    });

    test('应该返回系统默认主题模式', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.themeMode, ThemeMode.system);

      provider.dispose();
    });

    test('应该返回有效的颜色值', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.primaryColor, isNotNull);
      // ignore: deprecated_member_use
      expect(provider.primaryColor.alpha, equals(255));

      provider.dispose();
    });
  });

  group('AppProvider Getter测试', () {
    test('isFloatingWindowActive初始为false', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.isFloatingWindowActive, isFalse);

      provider.dispose();
    });

    test('isContentCaptureActive初始为false', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.isContentCaptureActive, isFalse);

      provider.dispose();
    });

    test('capturedContents初始为空列表', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.capturedContents, isEmpty);

      provider.dispose();
    });

    test('appSettings应该返回非null值', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.appSettings, isNotNull);

      provider.dispose();
    });

    test('filterSettings应该返回非null值', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.filterSettings, isNotNull);

      provider.dispose();
    });

    test('privacySettings应该返回非null值', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.privacySettings, isNotNull);

      provider.dispose();
    });
  });

  group('AppProvider 数据管理', () {
    test('应该能够清除捕获的内容', () {
      // Arrange
      final provider = AppProvider();

      // Act
      provider.clearCapturedContents();

      // Assert
      expect(provider.capturedContents, isEmpty);

      provider.dispose();
    });

    test('updateData应该触发通知', () {
      // Arrange
      final provider = AppProvider();
      var notificationCount = 0;

      provider.addListener(() {
        notificationCount++;
      });

      // Act
      provider.updateData(const AppState(
        themeMode: ThemeMode.dark,
      ));

      // Assert
      expect(notificationCount, greaterThan(0));
      expect(provider.data?.themeMode, ThemeMode.dark);

      provider.dispose();
    });

    test('dispose后不应该触发通知', () {
      // Arrange
      final provider = AppProvider();

      // Act
      provider.dispose();

      // Assert
      expect(provider.isDisposed, isTrue);
    });
  });

  group('AppProvider 状态管理', () {
    test('setLoading应该正确更新加载状态', () {
      // Arrange
      final provider = AppProvider();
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

      provider.dispose();
    });

    test('setError应该正确设置错误信息', () {
      // Arrange
      final provider = AppProvider();
      var notificationCount = 0;

      provider.addListener(() {
        notificationCount++;
      });

      // Act
      provider.setError('测试错误');

      // Assert
      expect(provider.error, equals('测试错误'));
      expect(notificationCount, greaterThan(0));

      provider.dispose();
    });

    test('clearError应该清除错误信息', () {
      // Arrange
      final provider = AppProvider();
      provider.setError('测试错误');
      expect(provider.error, isNotNull);

      // Act
      provider.clearError();

      // Assert
      expect(provider.error, isNull);

      provider.dispose();
    });
  });

  group('AppProvider 快照功能', () {
    late AppProvider provider;

    setUp(() {
      provider = AppProvider();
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

  group('AppProvider 错误处理', () {
    test('连续setError应该保留最后一个错误', () {
      // Arrange
      final provider = AppProvider();

      // Act
      provider.setError('错误1');
      provider.setError('错误2');
      provider.setError('错误3');

      // Assert
      expect(provider.error, equals('错误3'));

      provider.dispose();
    });

    test('空错误字符串应该抛出异常', () {
      // Arrange
      var notificationCount = 0;
      final provider = AppProvider();
      provider.addListener(() {
        notificationCount++;
      });

      // Act & Assert - 空错误字符串会抛出异常
      expect(() => provider.setError(''), throwsArgumentError);
      expect(notificationCount, equals(0));

      provider.dispose();
    });

    test('setError会自动设置isLoading为false', () {
      // Arrange
      final provider = AppProvider();
      provider.setLoading(true);
      expect(provider.isLoading, isTrue);

      // Act
      provider.setError('测试错误');

      // Assert
      expect(provider.isLoading, isFalse);

      provider.dispose();
    });
  });

  group('AppProvider ProviderBase方法', () {
    test('dispose后调用setLoading应该抛出异常', () {
      // Arrange
      final provider = AppProvider();
      provider.dispose();

      // Act & Assert
      expect(
        () => provider.setLoading(true),
        throwsStateError,
      );
    });

    test('dispose后调用setError应该抛出异常', () {
      // Arrange
      final provider = AppProvider();
      provider.dispose();

      // Act & Assert
      expect(
        () => provider.setError('错误'),
        throwsStateError,
      );
    });

    test('dispose后调用updateData应该抛出异常', () {
      // Arrange
      final provider = AppProvider();
      provider.dispose();

      // Act & Assert
      expect(
        () => provider.updateData(const AppState()),
        throwsStateError,
      );
    });
  });

  group('AppProvider 并发和边界条件', () {
    test('多个监听器应该都被调用', () {
      // Arrange
      final provider = AppProvider();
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

      provider.dispose();
    });

    test('移除监听器后不应该被调用', () {
      // Arrange
      final provider = AppProvider();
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

      provider.dispose();
    });

    test('多次setLoading相同值不应该重复触发通知', () {
      // Arrange
      final provider = AppProvider();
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

      provider.dispose();
    });

    test('updateData应该清除错误状态', () {
      // Arrange
      final provider = AppProvider();
      provider.setError('测试错误');
      expect(provider.error, isNotNull);

      // Act
      provider.updateData(const AppState());

      // Assert
      expect(provider.error, isNull);

      provider.dispose();
    });

    test('updateData应该更新lastUpdated时间戳', () async {
      // Arrange
      final provider = AppProvider();
      final beforeUpdate = provider.lastUpdated;

      // Act
      await Future.delayed(const Duration(milliseconds: 10));
      provider.updateData(const AppState());

      // Assert
      expect(provider.lastUpdated.isAfter(beforeUpdate), isTrue);

      provider.dispose();
    });
  });

  group('AppProvider AppState管理', () {
    test('应该正确复制AppState', () {
      // Arrange
      final state1 = const AppState();
      final state2 = state1.copyWith(
        themeMode: ThemeMode.dark,
        primaryColor: Colors.blue,
      );

      // Assert
      expect(state1.themeMode, ThemeMode.system);
      expect(state2.themeMode, ThemeMode.dark);
      expect(state2.primaryColor, Colors.blue);
      // 未修改的字段应该保持原值
      expect(state2.isFloatingWindowActive, state1.isFloatingWindowActive);
    });

    test('AppState.copyWith应该保留所有字段', () {
      // Arrange
      final originalState = const AppState(
        isInitialized: true,
        themeMode: ThemeMode.dark,
        primaryColor: Color(0xFF2196F3),
        isFloatingWindowActive: true,
        isContentCaptureActive: true,
      );

      final newState = originalState.copyWith(
        themeMode: ThemeMode.light,
      );

      // Assert
      expect(newState.themeMode, ThemeMode.light);
      expect(newState.isInitialized, originalState.isInitialized);
      expect(newState.primaryColor, originalState.primaryColor);
      expect(newState.isFloatingWindowActive,
          originalState.isFloatingWindowActive);
      expect(newState.isContentCaptureActive,
          originalState.isContentCaptureActive);
    });

    test('AppState.toString应该正确格式化', () {
      // Arrange
      final state = const AppState(
        isInitialized: true,
        themeMode: ThemeMode.dark,
        primaryColor: Color(0xFF2196F3),
      );

      // Act
      final str = state.toString();

      // Assert
      expect(str, contains('isInitialized: true'));
      expect(str, contains('themeMode: ThemeMode.dark'));
      expect(str, contains('capturedContents'));
    });
  });

  group('AppProvider ID管理', () {
    test('不同实例应该有相同ID', () {
      // Act
      final provider1 = AppProvider();
      final provider2 = AppProvider();

      // Assert
      expect(provider1.id, equals(provider2.id));

      provider1.dispose();
      provider2.dispose();
    });

    test('ID应该符合格式', () {
      // Act
      final provider = AppProvider();

      // Assert
      expect(provider.id, equals('app_provider'));

      provider.dispose();
    });
  });
}
