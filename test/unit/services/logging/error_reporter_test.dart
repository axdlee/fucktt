// ignore_for_file: prefer_const_constructors
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/services/logging/error_reporter.dart';
import 'package:value_filter/abstract/i_error_reporter.dart';

/// T085: ErrorReporter 单元测试
///
/// 测试覆盖率目标：>90%
void main() {
  late ErrorReporter reporter;

  setUp(() {
    reporter = ErrorReporter(
      dsn: 'test_dsn',
      environment: 'test',
      enabled: true,
      sampleRate: 1.0,
    );
  });

  group('ErrorReporter - 基础功能', () {
    test('应该正确初始化', () {
      expect(reporter.sentryDSN, 'test_dsn');
      expect(reporter.environment, 'test');
      expect(reporter.enabled, true);
      expect(reporter.sampleRate, 1.0);
    });

    test('应该支持默认初始化参数', () {
      final defaultReporter = ErrorReporter();

      expect(defaultReporter.sentryDSN, '');
      expect(defaultReporter.environment, 'development');
      expect(defaultReporter.enabled, true);
      expect(defaultReporter.sampleRate, 1.0);
    });

    test('应该设置启用状态', () {
      reporter.setEnabled(false);

      expect(reporter.enabled, false);
    });

    test('应该设置采样率', () {
      reporter.setSampleRate(0.5);

      expect(reporter.sampleRate, 0.5);
    });

    test('应该在采样率小于0时抛出异常', () {
      expect(
        () => reporter.setSampleRate(-0.1),
        throwsArgumentError,
      );
    });

    test('应该在采样率大于1时抛出异常', () {
      expect(
        () => reporter.setSampleRate(1.1),
        throwsArgumentError,
      );
    });

    test('应该接受采样率边界值0', () {
      reporter.setSampleRate(0.0);

      expect(reporter.sampleRate, 0.0);
    });

    test('应该接受采样率边界值1', () {
      reporter.setSampleRate(1.0);

      expect(reporter.sampleRate, 1.0);
    });
  });

  group('ErrorReporter - 错误上报', () {
    test('应该上报错误', () {
      final error = Exception('Test error');
      final stackTrace = StackTrace.current;

      // 不应该抛出异常
      reporter.reportError(error, stackTrace);
    });

    // 注意：由于Dart空安全，编译时就会阻止null值传递，此测试已移除

    test('应该支持无堆栈跟踪的错误', () {
      final error = Exception('Test error');

      // 不应该抛出异常
      reporter.reportError(error, null);
    });

    test('应该支持带上下文的错误', () {
      final error = Exception('Test error');
      final context = {'key': 'value', 'count': 42};

      // 不应该抛出异常
      reporter.reportError(error, null, context: context);
    });
  });

  group('ErrorReporter - 消息上报', () {
    test('应该上报消息', () {
      // 不应该抛出异常
      reporter.reportMessage('Test message');
    });

    test('应该在消息为空时抛出异常', () {
      expect(
        () => reporter.reportMessage(''),
        throwsArgumentError,
      );
    });

    test('应该支持不同级别的消息', () {
      // 不应该抛出异常
      reporter.reportMessage('Debug message', level: SentryLevel.debug);
      reporter.reportMessage('Info message', level: SentryLevel.info);
      reporter.reportMessage('Warning message', level: SentryLevel.warning);
      reporter.reportMessage('Error message', level: SentryLevel.error);
      reporter.reportMessage('Fatal message', level: SentryLevel.fatal);
    });

    test('应该支持带上下文的消息', () {
      final context = {'module': 'test', 'action': 'validate'};

      // 不应该抛出异常
      reporter.reportMessage('Test message', context: context);
    });

    test('应该默认使用info级别', () {
      // 不应该抛出异常
      reporter.reportMessage('Default level message');
    });
  });

  group('ErrorReporter - 异常捕获', () {
    test('应该捕获异常', () {
      final exception = Exception('Test exception');
      final stackTrace = StackTrace.current;

      // 不应该抛出异常
      reporter.captureException(exception, stackTrace: stackTrace);
    });

    // 注意：由于Dart空安全，编译时就会阻止null值传递，此测试已移除

    test('应该支持无堆栈跟踪的异常', () {
      final exception = Exception('Test exception');

      // 不应该抛出异常
      reporter.captureException(exception);
    });

    test('应该支持带上下文的异常', () {
      final exception = Exception('Test exception');
      final context = {'error_code': 'E001', 'module': 'payment'};

      // 不应该抛出异常
      reporter.captureException(exception, context: context);
    });

    test('应该捕获不同类型的异常', () {
      // 不应该抛出异常
      reporter.captureException(Exception('Exception'));
      reporter.captureException(Error());
      reporter.captureException('String error');
      reporter.captureException(42);
    });
  });

  group('ErrorReporter - 用户管理', () {
    test('应该设置用户上下文', () {
      final user = UserContext(
        id: 'user_123',
        username: 'testuser',
        email: 'test@example.com',
      );

      // 不应该抛出异常
      reporter.setUser(user);
    });

    // 注意：由于Dart空安全，编译时就会阻止null值传递，此测试已移除

    test('应该支持带额外信息的用户', () {
      final user = UserContext(
        id: 'user_123',
        username: 'testuser',
        email: 'test@example.com',
        extra: {'role': 'admin', 'subscription': 'premium'},
      );

      // 不应该抛出异常
      reporter.setUser(user);
    });

    test('应该支持只有ID的用户', () {
      final user = UserContext(id: 'user_123');

      // 不应该抛出异常
      reporter.setUser(user);
    });

    test('应该清除用户上下文', () {
      final user = UserContext(id: 'user_123');
      reporter.setUser(user);

      // 不应该抛出异常
      reporter.clearUser();
    });
  });

  group('ErrorReporter - 面包屑', () {
    test('应该添加面包屑', () {
      final breadcrumb = Breadcrumb(
        message: 'User clicked button',
        category: BreadcrumbCategory.user,
        level: BreadcrumbLevel.info,
      );

      // 不应该抛出异常
      reporter.addBreadcrumb(breadcrumb);
    });

    // 注意：由于Dart空安全，编译时就会阻止null值传递，此测试已移除

    test('应该支持不同类别的面包屑', () {
      // 不应该抛出异常
      reporter.addBreadcrumb(Breadcrumb(
        message: 'User action',
        category: BreadcrumbCategory.user,
      ));
      reporter.addBreadcrumb(Breadcrumb(
        message: 'HTTP request',
        category: BreadcrumbCategory.http,
      ));
      reporter.addBreadcrumb(Breadcrumb(
        message: 'Navigation',
        category: BreadcrumbCategory.navigation,
      ));
      reporter.addBreadcrumb(Breadcrumb(
        message: 'Error occurred',
        category: BreadcrumbCategory.error,
      ));
      reporter.addBreadcrumb(Breadcrumb(
        message: 'Custom event',
        category: BreadcrumbCategory.custom,
      ));
    });

    test('应该支持不同级别的面包屑', () {
      // 不应该抛出异常
      reporter.addBreadcrumb(Breadcrumb(
        message: 'Debug',
        category: BreadcrumbCategory.custom,
        level: BreadcrumbLevel.debug,
      ));
      reporter.addBreadcrumb(Breadcrumb(
        message: 'Info',
        category: BreadcrumbCategory.custom,
        level: BreadcrumbLevel.info,
      ));
      reporter.addBreadcrumb(Breadcrumb(
        message: 'Warning',
        category: BreadcrumbCategory.custom,
        level: BreadcrumbLevel.warning,
      ));
      reporter.addBreadcrumb(Breadcrumb(
        message: 'Error',
        category: BreadcrumbCategory.custom,
        level: BreadcrumbLevel.error,
      ));
    });

    test('应该支持带数据的面包屑', () {
      final breadcrumb = Breadcrumb(
        message: 'API call',
        category: BreadcrumbCategory.http,
        data: {'url': '/api/users', 'method': 'GET', 'status': 200},
      );

      // 不应该抛出异常
      reporter.addBreadcrumb(breadcrumb);
    });

    test('应该支持自定义时间戳的面包屑', () {
      final timestamp = DateTime.now().subtract(Duration(hours: 1));
      final breadcrumb = Breadcrumb(
        message: 'Past event',
        category: BreadcrumbCategory.custom,
        timestamp: timestamp,
      );

      // 不应该抛出异常
      reporter.addBreadcrumb(breadcrumb);
    });

    test('应该清除面包屑', () {
      reporter.addBreadcrumb(Breadcrumb(
        message: 'Test',
        category: BreadcrumbCategory.custom,
      ));

      // 不应该抛出异常
      reporter.clearBreadcrumbs();
    });
  });

  group('ErrorReporter - 上下文管理', () {
    test('应该设置上下文', () {
      final context = {'module': 'payment', 'version': '1.0.0'};

      // 不应该抛出异常
      reporter.setContext('app_info', context);
    });

    test('应该在键为空时抛出异常', () {
      final context = {'key': 'value'};

      expect(
        () => reporter.setContext('', context),
        throwsArgumentError,
      );
    });

    // 注意：由于Dart空安全，编译时就会阻止null值传递，此测试已移除

    test('应该支持多个上下文', () {
      final context1 = {'module': 'payment'};
      final context2 = {'user_tier': 'premium'};
      final context3 = {
        'feature_flags': {'new_ui': true}
      };

      // 不应该抛出异常
      reporter.setContext('module_info', context1);
      reporter.setContext('user_info', context2);
      reporter.setContext('features', context3);
    });

    test('应该清除指定上下文', () {
      final context = {'key': 'value'};
      reporter.setContext('test_context', context);

      // 不应该抛出异常
      reporter.clearContext('test_context');
    });

    test('应该在清除上下文时键为空时抛出异常', () {
      expect(
        () => reporter.clearContext(''),
        throwsArgumentError,
      );
    });

    test('应该清除所有上下文', () {
      reporter.setContext('context1', {'key1': 'value1'});
      reporter.setContext('context2', {'key2': 'value2'});

      // 不应该抛出异常
      reporter.clearContexts();
    });

    test('应该支持覆盖已有上下文', () {
      reporter.setContext('test', {'old': 'value'});
      reporter.setContext('test', {'new': 'value'});

      // 不应该抛出异常
    });
  });

  group('ErrorReporter - 集成场景', () {
    test('应该支持完整的错误上报流程', () {
      // 设置用户
      reporter.setUser(UserContext(
        id: 'user_123',
        username: 'testuser',
        email: 'test@example.com',
      ));

      // 设置上下文
      reporter.setContext('app_info', {
        'version': '1.0.0',
        'platform': 'iOS',
      });

      // 添加面包屑
      reporter.addBreadcrumb(Breadcrumb(
        message: 'User navigated to payment page',
        category: BreadcrumbCategory.navigation,
      ));

      reporter.addBreadcrumb(Breadcrumb(
        message: 'User clicked pay button',
        category: BreadcrumbCategory.user,
      ));

      // 上报错误
      final error = Exception('Payment failed');
      reporter.reportError(error, StackTrace.current, context: {
        'amount': 99.99,
        'currency': 'USD',
      });

      // 清理
      reporter.clearUser();
      reporter.clearBreadcrumbs();
      reporter.clearContexts();
    });

    test('应该支持禁用后不上报', () {
      reporter.setEnabled(false);

      // 即使禁用，也不应该抛出异常
      reporter.reportError(Exception('Test'), null);
      reporter.reportMessage('Test message');
    });

    test('应该支持采样率控制', () {
      reporter.setSampleRate(0.0);

      // 不应该抛出异常
      reporter.reportError(Exception('Test'), null);
    });
  });
}
