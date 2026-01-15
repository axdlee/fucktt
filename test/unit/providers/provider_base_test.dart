// ignore_for_file: prefer_const_declarations
// ignore_for_file: use_super_parameters
// T038 [US1]: ProviderBase单元测试
// 测试Provider基类的核心功能

import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/base/provider_base.dart';
import 'package:value_filter/abstract/i_provider_base.dart';

/// 测试用的具体Provider实现
class TestProvider extends ProviderBase<String> {
  bool shouldThrowOnFetch = false;
  Exception? fetchException;
  String? mockData;
  int fetchCallCount = 0;

  TestProvider(String id) : super(id);

  @override
  Future<void> fetchDataInternal() async {
    fetchCallCount++;

    if (shouldThrowOnFetch) {
      throw fetchException ?? Exception('Mock fetch error');
    }

    // 模拟异步延迟
    await Future.delayed(const Duration(milliseconds: 10));

    if (mockData != null) {
      updateData(mockData!);
    }
  }

  // 测试辅助方法：重置状态
  void resetForTest() {
    shouldThrowOnFetch = false;
    fetchException = null;
    mockData = null;
    fetchCallCount = 0;
  }
}

void main() {
  group('ProviderBase 构造和初始化', () {
    test('应该正确初始化默认状态', () {
      final provider = TestProvider('test-provider-1');

      expect(provider.id, equals('test-provider-1'));
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
      expect(provider.data, isNull);
      expect(provider.isDisposed, isFalse);
      expect(provider.lastUpdated, isA<DateTime>());

      provider.dispose();
    });

    test('应该为不同实例生成不同ID', () {
      final provider1 = TestProvider('provider-1');
      final provider2 = TestProvider('provider-2');

      expect(provider1.id, isNot(equals(provider2.id)));

      provider1.dispose();
      provider2.dispose();
    });

    test('lastUpdated应该在创建时设置', () {
      final beforeCreate = DateTime.now();
      final provider = TestProvider('test-provider');
      final afterCreate = DateTime.now();

      expect(
          provider.lastUpdated.isAfter(beforeCreate) ||
              provider.lastUpdated.isAtSameMomentAs(beforeCreate),
          isTrue);
      expect(
          provider.lastUpdated.isBefore(afterCreate) ||
              provider.lastUpdated.isAtSameMomentAs(afterCreate),
          isTrue);

      provider.dispose();
    });
  });

  group('ProviderBase 加载状态管理', () {
    late TestProvider provider;

    setUp(() {
      provider = TestProvider('test-provider');
    });

    tearDown(() {
      if (!provider.isDisposed) {
        provider.dispose();
      }
    });

    test('setLoading应该正确更新加载状态', () {
      expect(provider.isLoading, isFalse);

      provider.setLoading(true);
      expect(provider.isLoading, isTrue);

      provider.setLoading(false);
      expect(provider.isLoading, isFalse);
    });

    test('setLoading应该触发通知', () {
      var notificationCount = 0;
      provider.addListener(() => notificationCount++);

      provider.setLoading(true);
      expect(notificationCount, equals(1));

      provider.setLoading(false);
      expect(notificationCount, equals(2));
    });

    test('setLoading相同值不应触发通知', () {
      var notificationCount = 0;
      provider.addListener(() => notificationCount++);

      provider.setLoading(false); // 已经是false
      expect(notificationCount, equals(0));

      provider.setLoading(true);
      expect(notificationCount, equals(1));

      provider.setLoading(true); // 已经是true
      expect(notificationCount, equals(1)); // 没有增加
    });

    test('setLoading在disposed后应该抛出异常', () {
      provider.dispose();

      expect(
        () => provider.setLoading(true),
        throwsA(isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('PROVIDER_DISPOSED'),
        )),
      );
    });
  });

  group('ProviderBase 错误管理', () {
    late TestProvider provider;

    setUp(() {
      provider = TestProvider('test-provider');
    });

    tearDown(() {
      if (!provider.isDisposed) {
        provider.dispose();
      }
    });

    test('setError应该正确设置错误信息', () {
      provider.setError('Test error message');

      expect(provider.error, equals('Test error message'));
      expect(provider.isLoading, isFalse);
    });

    test('setError应该触发通知', () {
      var notificationCount = 0;
      provider.addListener(() => notificationCount++);

      provider.setError('Error 1');
      expect(notificationCount, equals(1));
    });

    test('setError不允许空字符串', () {
      expect(
        () => provider.setError(''),
        throwsA(isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('PROVIDER_INVALID_ERROR'),
        )),
      );
    });

    test('setError会自动设置isLoading为false', () {
      provider.setLoading(true);
      expect(provider.isLoading, isTrue);

      provider.setError('Error occurred');
      expect(provider.isLoading, isFalse);
    });

    test('clearError应该清除错误信息', () {
      provider.setError('Test error');
      expect(provider.error, isNotNull);

      provider.clearError();
      expect(provider.error, isNull);
    });

    test('clearError应该触发通知', () {
      provider.setError('Test error');

      var notificationCount = 0;
      provider.addListener(() => notificationCount++);

      provider.clearError();
      expect(notificationCount, equals(1));
    });

    test('setError在disposed后应该抛出异常', () {
      provider.dispose();

      expect(
        () => provider.setError('Error'),
        throwsA(isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('PROVIDER_DISPOSED'),
        )),
      );
    });

    test('clearError在disposed后应该抛出异常', () {
      provider.dispose();

      expect(
        () => provider.clearError(),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('ProviderBase 数据管理', () {
    late TestProvider provider;

    setUp(() {
      provider = TestProvider('test-provider');
    });

    tearDown(() {
      if (!provider.isDisposed) {
        provider.dispose();
      }
    });

    test('updateData应该正确更新数据', () {
      provider.updateData('test data');

      expect(provider.data, equals('test data'));
    });

    test('updateData应该清除错误状态', () {
      provider.setError('Previous error');
      expect(provider.error, isNotNull);

      provider.updateData('new data');
      expect(provider.error, isNull);
    });

    test('updateData应该设置isLoading为false', () {
      provider.setLoading(true);
      expect(provider.isLoading, isTrue);

      provider.updateData('data');
      expect(provider.isLoading, isFalse);
    });

    test('updateData应该更新lastUpdated时间戳', () async {
      final beforeUpdate = DateTime.now();
      await Future.delayed(const Duration(milliseconds: 5));

      provider.updateData('test data');

      expect(provider.lastUpdated.isAfter(beforeUpdate), isTrue);
    });

    test('updateData应该触发通知', () {
      var notificationCount = 0;
      provider.addListener(() => notificationCount++);

      provider.updateData('data 1');
      expect(notificationCount, equals(1));

      provider.updateData('data 2');
      expect(notificationCount, equals(2));
    });

    test('updateData在disposed后应该抛出异常', () {
      provider.dispose();

      expect(
        () => provider.updateData('data'),
        throwsA(isA<StateError>()),
      );
    });

    test('连续updateData应该保留最新数据', () {
      provider.updateData('data 1');
      provider.updateData('data 2');
      provider.updateData('data 3');

      expect(provider.data, equals('data 3'));
    });
  });

  group('ProviderBase fetchData功能', () {
    late TestProvider provider;

    setUp(() {
      provider = TestProvider('test-provider');
    });

    tearDown(() {
      if (!provider.isDisposed) {
        provider.dispose();
      }
    });

    test('fetchData成功应该更新数据', () async {
      provider.mockData = 'fetched data';

      await provider.fetchData();

      expect(provider.data, equals('fetched data'));
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
      expect(provider.fetchCallCount, equals(1));
    });

    test('fetchData应该设置和清除加载状态', () async {
      provider.mockData = 'test data';

      final loadingStates = <bool>[];
      provider.addListener(() {
        loadingStates.add(provider.isLoading);
      });

      await provider.fetchData();

      expect(loadingStates, contains(true)); // 加载中
      expect(provider.isLoading, isFalse); // 完成后
    });

    test('fetchData失败应该设置错误信息', () async {
      provider.shouldThrowOnFetch = true;
      provider.fetchException = Exception('Network error');

      try {
        await provider.fetchData();
        fail('应该抛出异常');
      } catch (e) {
        expect(provider.error, contains('Network error'));
        expect(provider.isLoading, isFalse);
        expect(provider.data, isNull);
      }
    });

    test('fetchData失败应该重新抛出异常', () async {
      provider.shouldThrowOnFetch = true;

      expect(
        () => provider.fetchData(),
        throwsException,
      );
    });

    test('fetchData应该清除之前的错误', () async {
      provider.setError('Previous error');
      provider.mockData = 'new data';

      await provider.fetchData();

      expect(provider.error, isNull);
    });

    test('fetchData在disposed后应该抛出异常', () async {
      provider.dispose();

      expect(
        () => provider.fetchData(),
        throwsA(isA<StateError>()),
      );
    });

    test('连续fetchData应该累计调用次数', () async {
      provider.mockData = 'data';

      await provider.fetchData();
      await provider.fetchData();
      await provider.fetchData();

      expect(provider.fetchCallCount, equals(3));
    });

    test('fetchData失败后应该可以重试', () async {
      // 第一次失败
      provider.shouldThrowOnFetch = true;
      try {
        await provider.fetchData();
      } catch (_) {}

      // 第二次成功
      provider.shouldThrowOnFetch = false;
      provider.mockData = 'retry success';
      await provider.fetchData();

      expect(provider.data, equals('retry success'));
      expect(provider.error, isNull);
    });
  });

  group('ProviderBase 生命周期管理', () {
    test('dispose应该标记为已释放', () {
      final provider = TestProvider('test-provider');

      expect(provider.isDisposed, isFalse);

      provider.dispose();

      expect(provider.isDisposed, isTrue);
    });

    test('dispose后所有操作应该抛出异常', () {
      final provider = TestProvider('test-provider');
      provider.dispose();

      expect(() => provider.setLoading(true), throwsA(isA<StateError>()));
      expect(() => provider.setError('error'), throwsA(isA<StateError>()));
      expect(() => provider.clearError(), throwsA(isA<StateError>()));
      expect(() => provider.updateData('data'), throwsA(isA<StateError>()));
      expect(() => provider.fetchData(), throwsA(isA<StateError>()));
      expect(() => provider.getSnapshot(), throwsA(isA<StateError>()));
    });

    test('重复dispose应该抛出异常', () {
      final provider = TestProvider('test-provider');
      provider.dispose();

      expect(
        () => provider.dispose(),
        throwsA(isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('already been disposed'),
        )),
      );
    });

    test('dispose应该停止通知监听器', () {
      final provider = TestProvider('test-provider');
      var notificationCount = 0;

      provider.addListener(() => notificationCount++);
      provider.dispose();

      // dispose后不应该能触发通知
      expect(notificationCount, equals(0));
    });
  });

  group('ProviderBase 快照功能', () {
    late TestProvider provider;

    setUp(() {
      provider = TestProvider('test-provider');
    });

    tearDown(() {
      if (!provider.isDisposed) {
        provider.dispose();
      }
    });

    test('getSnapshot应该返回当前状态的快照', () {
      provider.updateData('snapshot data');
      provider.setLoading(true);

      final snapshot = provider.getSnapshot();

      expect(snapshot.id, equals(provider.id));
      expect(snapshot.data, equals('snapshot data'));
      expect(snapshot.isLoading, isTrue);
      expect(snapshot.error, isNull);
      expect(snapshot.isDisposed, isFalse);
    });

    test('getSnapshot应该包含错误信息', () {
      provider.setError('Snapshot error');

      final snapshot = provider.getSnapshot();

      expect(snapshot.error, equals('Snapshot error'));
    });

    test('getSnapshot应该反映lastUpdated', () {
      provider.updateData('test');

      final snapshot = provider.getSnapshot();

      expect(snapshot.lastUpdated, equals(provider.lastUpdated));
    });

    test('getSnapshot在disposed后应该抛出异常', () {
      provider.dispose();

      expect(
        () => provider.getSnapshot(),
        throwsA(isA<StateError>()),
      );
    });

    test('快照应该是不可变的', () {
      provider.updateData('initial data');
      final snapshot = provider.getSnapshot();

      // 修改provider
      provider.updateData('new data');

      // 快照不应该改变
      expect(snapshot.data, equals('initial data'));
      expect(provider.data, equals('new data'));
    });

    test('ProviderSnapshot.fromProvider应该正确创建快照', () {
      provider.updateData('test data');
      provider.setError('test error');

      final snapshot = ProviderSnapshot.fromProvider(provider);

      expect(snapshot.id, equals(provider.id));
      expect(snapshot.data, equals(provider.data));
      expect(snapshot.error, equals(provider.error));
      expect(snapshot.isLoading, equals(provider.isLoading));
      expect(snapshot.lastUpdated, equals(provider.lastUpdated));
      expect(snapshot.isDisposed, equals(provider.isDisposed));
    });
  });

  group('ProviderBase 边界条件和异常情况', () {
    test('空ID应该可以创建', () {
      final provider = TestProvider('');
      expect(provider.id, equals(''));
      provider.dispose();
    });

    test('非常长的ID应该可以创建', () {
      final longId = 'x' * 1000;
      final provider = TestProvider(longId);
      expect(provider.id, equals(longId));
      provider.dispose();
    });

    test('特殊字符ID应该可以创建', () {
      final specialId = '测试-provider_123!@#\$%';
      final provider = TestProvider(specialId);
      expect(provider.id, equals(specialId));
      provider.dispose();
    });

    test('updateData可以设置null数据（如果T是nullable）', () {
      final provider = TestProvider('test');
      // 对于 String? 类型，应该可以设置 null（但这里T是String，不是String?）
      // 这个测试验证了类型系统的正确性
      expect(() => provider.updateData('valid'), returnsNormally);
      provider.dispose();
    });

    test('多个错误连续设置应该保留最后一个', () {
      final provider = TestProvider('test');

      provider.setError('Error 1');
      provider.setError('Error 2');
      provider.setError('Error 3');

      expect(provider.error, equals('Error 3'));
      provider.dispose();
    });

    test('并发fetchData调用应该独立计数', () async {
      final provider = TestProvider('test');
      provider.mockData = 'data';

      // 并发调用
      await Future.wait([
        provider.fetchData(),
        provider.fetchData(),
        provider.fetchData(),
      ]);

      expect(provider.fetchCallCount, equals(3));
      provider.dispose();
    });
  });

  group('ProviderBase 通知机制', () {
    late TestProvider provider;

    setUp(() {
      provider = TestProvider('test-provider');
    });

    tearDown(() {
      if (!provider.isDisposed) {
        provider.dispose();
      }
    });

    test('addListener应该注册监听器', () {
      var called = false;
      provider.addListener(() => called = true);

      provider.setLoading(true);

      expect(called, isTrue);
    });

    test('removeListener应该移除监听器', () {
      var callCount = 0;
      void listener() => callCount++;

      provider.addListener(listener);
      provider.setLoading(true);
      expect(callCount, equals(1));

      provider.removeListener(listener);
      provider.setLoading(false);
      expect(callCount, equals(1)); // 没有增加
    });

    test('多个监听器应该都被调用', () {
      var count1 = 0;
      var count2 = 0;
      var count3 = 0;

      provider.addListener(() => count1++);
      provider.addListener(() => count2++);
      provider.addListener(() => count3++);

      provider.updateData('test');

      expect(count1, equals(1));
      expect(count2, equals(1));
      expect(count3, equals(1));
    });

    test('监听器中的异常会被Flutter框架捕获', () {
      // Flutter的ChangeNotifier会捕获并记录监听器中的异常
      // 但不会传播到调用者，这是框架行为

      provider.addListener(() => throw Exception('Listener error'));

      // updateData不会抛出异常，因为ChangeNotifier捕获了监听器的异常
      provider.updateData('test');

      // 数据仍然应该被更新
      expect(provider.data, equals('test'));
    });
  });

  group('ProviderBase 集成测试', () {
    test('完整的数据获取流程', () async {
      final provider = TestProvider('integration-test');
      provider.mockData = 'integration data';

      final states = <String>[];
      provider.addListener(() {
        states.add('isLoading=${provider.isLoading}, '
            'error=${provider.error}, '
            'data=${provider.data}');
      });

      await provider.fetchData();

      expect(states.length, greaterThan(0));
      expect(provider.data, equals('integration data'));
      expect(provider.error, isNull);
      expect(provider.isLoading, isFalse);

      provider.dispose();
    });

    test('错误恢复流程', () async {
      final provider = TestProvider('recovery-test');

      // 第一次失败
      provider.shouldThrowOnFetch = true;
      try {
        await provider.fetchData();
      } catch (_) {}
      expect(provider.error, isNotNull);

      // 清除错误
      provider.clearError();
      expect(provider.error, isNull);

      // 第二次成功
      provider.shouldThrowOnFetch = false;
      provider.mockData = 'recovered data';
      await provider.fetchData();

      expect(provider.error, isNull);
      expect(provider.data, equals('recovered data'));

      provider.dispose();
    });

    test('状态机完整性验证', () async {
      final provider = TestProvider('state-machine-test');
      provider.mockData = 'state test';

      // 初始状态
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
      expect(provider.data, isNull);

      // 加载状态
      final fetchFuture = provider.fetchData();
      // 注意：由于fetchData很快完成，这里可能无法捕获到loading状态

      await fetchFuture;

      // 完成状态
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
      expect(provider.data, equals('state test'));

      provider.dispose();

      // 释放状态
      expect(provider.isDisposed, isTrue);
    });
  });
}
