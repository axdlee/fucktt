// ignore_for_file: prefer_const_constructors
// ignore_for_file: no_leading_underscores_for_local_identifiers
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:value_filter/services/audit/audit_logger.dart';
import 'package:value_filter/abstract/i_audit_logger.dart';
import 'package:value_filter/models/audit_event_model.dart';
import 'dart:io';

/// T087: AuditLogger 单元测试
///
/// 测试覆盖率目标：>90%
void main() {
  late AuditLogger logger;
  late Directory testDir;

  setUpAll(() async {
    // 初始化Hive用于测试
    testDir = Directory.systemTemp.createTempSync('audit_test_');
    Hive.init(testDir.path);

    // 注册审计事件适配器
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(AuditEventModelAdapter());
    }
    if (!Hive.isAdapterRegistered(11)) {
      Hive.registerAdapter(AuditEventStatusModelAdapter());
    }
  });

  setUp(() async {
    logger = AuditLogger();
    await logger.initialize();
  });

  tearDown(() async {
    await logger.clearLog();
  });

  tearDownAll(() async {
    await Hive.close();
    if (await testDir.exists()) {
      await testDir.delete(recursive: true);
    }
  });

  setUp(() async {
    logger = AuditLogger();
    await logger.initialize();
  });

  tearDownAll(() async {
    await Hive.close();
    if (await testDir.exists()) {
      await testDir.delete(recursive: true);
    }
  });

  AuditEvent _createTestEvent({
    String? id,
    String eventType = 'test_event',
    String userId = 'user_123',
    String action = 'test_action',
    AuditEventStatus status = AuditEventStatus.success,
  }) {
    return AuditEvent(
      id: id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      eventType: eventType,
      userId: userId,
      action: action,
      status: status,
    );
  }

  group('AuditLogger - 基础功能', () {
    test('应该正确初始化', () {
      expect(logger.storagePath, 'audit_log.json');
      expect(logger.maxSize, 10000);
      expect(logger.retentionDays, 90);
    });
  });

  group('AuditLogger - 事件记录', () {
    test('应该记录单个事件', () async {
      final event = _createTestEvent();

      await logger.logEvent(event);

      final count = await logger.getCount();
      expect(count, 1);
    });

    // 注意：由于Dart空安全，编译时就会阻止null值传递，此测试已移除

    test('应该在日志已满时抛出异常', () async {
      // 模拟填满日志 (maxSize = 10000)
      // 由于性能原因，只测试逻辑
      expect(
        () async {
          for (int i = 0; i < 10001; i++) {
            await logger.logEvent(_createTestEvent(id: 'event_$i'));
          }
        },
        throwsA(isA<AuditLogFullException>()),
      );
    });

    test('应该记录完整的事件信息', () async {
      final event = AuditEvent(
        id: 'evt_001',
        timestamp: DateTime.now(),
        eventType: 'user_login',
        userId: 'user_123',
        action: 'login',
        resource: '/api/auth/login',
        context: {'ip': '192.168.1.1', 'device': 'mobile'},
        status: AuditEventStatus.success,
      );

      await logger.logEvent(event);

      final events = await logger.getEvents();
      expect(events.length, 1);
      expect(events.first.id, 'evt_001');
      expect(events.first.eventType, 'user_login');
      expect(events.first.userId, 'user_123');
      expect(events.first.action, 'login');
      expect(events.first.resource, '/api/auth/login');
      expect(events.first.context?['ip'], '192.168.1.1');
      expect(events.first.status, AuditEventStatus.success);
    });

    test('应该记录失败事件', () async {
      final event = AuditEvent(
        id: 'evt_002',
        timestamp: DateTime.now(),
        eventType: 'data_access',
        userId: 'user_456',
        action: 'read',
        status: AuditEventStatus.failure,
        errorMessage: 'Permission denied',
      );

      await logger.logEvent(event);

      final events = await logger.getEvents();
      expect(events.first.status, AuditEventStatus.failure);
      expect(events.first.errorMessage, 'Permission denied');
    });

    test('应该记录pending状态事件', () async {
      final event = AuditEvent(
        id: 'evt_003',
        timestamp: DateTime.now(),
        eventType: 'approval',
        userId: 'user_789',
        action: 'approve',
        status: AuditEventStatus.pending,
      );

      await logger.logEvent(event);

      final events = await logger.getEvents();
      expect(events.first.status, AuditEventStatus.pending);
    });
  });

  group('AuditLogger - 批量记录', () {
    test('应该批量记录事件', () async {
      final events = List.generate(
        5,
        (i) => _createTestEvent(
          id: 'batch_$i',
          eventType: 'batch_event',
        ),
      );

      await logger.logEventBatch(events);

      final count = await logger.getCount();
      expect(count, 5);
    });

    test('应该在批量事件为空时抛出异常', () async {
      expect(
        () => logger.logEventBatch([]),
        throwsArgumentError,
      );
    });

    test('应该在批量记录超过容量时抛出异常', () async {
      final events = List.generate(
        10001,
        (i) => _createTestEvent(id: 'overflow_$i'),
      );

      expect(
        () => logger.logEventBatch(events),
        throwsA(isA<AuditLogFullException>()),
      );
    });
  });

  group('AuditLogger - 事件查询', () {
    setUp(() async {
      // 准备测试数据
      await logger.logEvent(_createTestEvent(
        id: 'evt_1',
        eventType: 'login',
        userId: 'user_1',
      ));
      await logger.logEvent(_createTestEvent(
        id: 'evt_2',
        eventType: 'logout',
        userId: 'user_1',
      ));
      await logger.logEvent(_createTestEvent(
        id: 'evt_3',
        eventType: 'login',
        userId: 'user_2',
      ));
    });

    test('应该查询所有事件', () async {
      final events = await logger.getEvents();

      expect(events.length, 3);
    });

    test('应该按事件类型查询', () async {
      final events = await logger.getEvents(eventType: 'login');

      expect(events.length, 2);
      expect(events.every((e) => e.eventType == 'login'), true);
    });

    test('应该按用户ID查询', () async {
      final events = await logger.getEvents(userId: 'user_1');

      expect(events.length, 2);
      expect(events.every((e) => e.userId == 'user_1'), true);
    });

    test('应该按时间范围查询', () async {
      final now = DateTime.now();
      final start = now.subtract(Duration(hours: 1));
      final end = now.add(Duration(hours: 1));

      final events = await logger.getEvents(start: start, end: end);

      expect(events.length, greaterThan(0));
    });

    test('应该支持组合过滤条件', () async {
      final events = await logger.getEvents(
        eventType: 'login',
        userId: 'user_1',
      );

      expect(events.length, 1);
      expect(events.first.eventType, 'login');
      expect(events.first.userId, 'user_1');
    });

    test('应该支持分页', () async {
      final page1 = await logger.getEvents(limit: 2, offset: 0);
      final page2 = await logger.getEvents(limit: 2, offset: 2);

      expect(page1.length, 2);
      expect(page2.length, 1);
      expect(page1.first.id, isNot(equals(page2.first.id)));
    });

    test('应该按时间倒序排序', () async {
      final events = await logger.getEvents();

      for (int i = 0; i < events.length - 1; i++) {
        expect(
          events[i].timestamp.isAfter(events[i + 1].timestamp) ||
              events[i].timestamp.isAtSameMomentAs(events[i + 1].timestamp),
          true,
        );
      }
    });
  });

  group('AuditLogger - 事件搜索', () {
    setUp(() async {
      await logger.logEvent(AuditEvent(
        id: 'search_1',
        timestamp: DateTime.now(),
        eventType: 'user_login',
        userId: 'john_doe',
        action: 'authenticate',
        resource: '/api/auth/login',
        status: AuditEventStatus.success,
      ));

      await logger.logEvent(AuditEvent(
        id: 'search_2',
        timestamp: DateTime.now(),
        eventType: 'data_access',
        userId: 'jane_smith',
        action: 'read_sensitive_data',
        resource: '/api/data/confidential',
        status: AuditEventStatus.failure,
      ));
    });

    test('应该在查询为空时抛出异常', () async {
      expect(
        () => logger.searchEvents(''),
        throwsArgumentError,
      );
    });

    test('应该按ID搜索', () async {
      final results = await logger.searchEvents('search_1');

      expect(results.length, greaterThan(0));
      expect(results.any((e) => e.id == 'search_1'), true);
    });

    test('应该按事件类型搜索', () async {
      final results = await logger.searchEvents('user_login');

      expect(results.length, greaterThan(0));
      expect(results.any((e) => e.eventType == 'user_login'), true);
    });

    test('应该按用户ID搜索', () async {
      final results = await logger.searchEvents('john_doe');

      expect(results.length, greaterThan(0));
      expect(results.any((e) => e.userId == 'john_doe'), true);
    });

    test('应该按动作搜索', () async {
      final results = await logger.searchEvents('authenticate');

      expect(results.length, greaterThan(0));
      expect(results.any((e) => e.action == 'authenticate'), true);
    });

    test('应该按资源搜索', () async {
      final results = await logger.searchEvents('auth/login');

      expect(results.length, greaterThan(0));
      expect(results.any((e) => e.resource?.contains('auth/login') ?? false),
          true);
    });

    test('应该按上下文搜索', () async {
      await logger.logEvent(AuditEvent(
        id: 'ctx_1',
        timestamp: DateTime.now(),
        eventType: 'test',
        userId: 'user_test',
        action: 'test',
        context: {'key': 'searchable_value'},
        status: AuditEventStatus.success,
      ));

      final results = await logger.searchEvents('searchable_value');

      expect(results.any((e) => e.id == 'ctx_1'), true);
    });

    test('应该支持不区分大小写搜索', () async {
      final results1 = await logger.searchEvents('JOHN_DOE');
      final results2 = await logger.searchEvents('john_doe');

      expect(results1.length, equals(results2.length));
    });

    test('应该支持正则表达式搜索', () async {
      final results = await logger.searchEvents(r'user_\w+');

      expect(results.length, greaterThan(0));
    });
  });

  group('AuditLogger - 日志导出', () {
    test('应该导出日志', () async {
      await logger.logEvent(_createTestEvent());

      // 不应该抛出异常
      await logger.exportLog('/tmp/audit.json');
    });

    test('应该在输出路径为空时抛出异常', () async {
      expect(
        () => logger.exportLog(''),
        throwsArgumentError,
      );
    });

    test('应该支持不同格式导出', () async {
      await logger.logEvent(_createTestEvent());

      // 不应该抛出异常
      await logger.exportLog('/tmp/audit.json', format: ExportFormat.json);
      await logger.exportLog('/tmp/audit.csv', format: ExportFormat.csv);
      await logger.exportLog('/tmp/audit.xml', format: ExportFormat.xml);
    });
  });

  group('AuditLogger - 日志清理', () {
    setUp(() async {
      await logger.logEvent(_createTestEvent(id: 'clear_1'));
      await logger.logEvent(_createTestEvent(id: 'clear_2'));
      await logger.logEvent(_createTestEvent(id: 'clear_3'));
    });

    test('应该清空所有日志', () async {
      await logger.clearLog();

      final count = await logger.getCount();
      expect(count, 0);
    });

    test('应该按时间清理日志', () async {
      final cutoff = DateTime.now();

      await Future.delayed(Duration(milliseconds: 10));
      await logger.logEvent(_createTestEvent(id: 'clear_4'));

      await logger.clearLog(before: cutoff);

      final remaining = await logger.getCount();
      expect(remaining, 1);
    });
  });

  group('AuditLogger - 统计信息', () {
    setUp(() async {
      await logger.logEvent(_createTestEvent(
        eventType: 'login',
        userId: 'user_1',
        status: AuditEventStatus.success,
      ));
      await logger.logEvent(_createTestEvent(
        eventType: 'login',
        userId: 'user_2',
        status: AuditEventStatus.success,
      ));
      await logger.logEvent(_createTestEvent(
        eventType: 'logout',
        userId: 'user_1',
        status: AuditEventStatus.success,
      ));
      await logger.logEvent(_createTestEvent(
        eventType: 'access_denied',
        userId: 'user_2',
        status: AuditEventStatus.failure,
      ));
    });

    test('应该获取统计信息', () {
      final stats = logger.getStats();

      expect(stats.totalEvents, 4);
      expect(stats.eventsByType['login'], 2);
      expect(stats.eventsByType['logout'], 1);
      expect(stats.eventsByType['access_denied'], 1);
      expect(stats.eventsByUser['user_1'], 2);
      expect(stats.eventsByUser['user_2'], 2);
      expect(stats.successCount, 3);
      expect(stats.failureCount, 1);
      expect(stats.timeRange, isNotNull);
    });

    test('应该按时间范围获取统计信息', () async {
      final now = DateTime.now();
      final start = now.subtract(Duration(hours: 1));
      final end = now.add(Duration(hours: 1));

      final range = DateTimeRange(start: start, end: end);
      final stats = logger.getStats(range: range);

      expect(stats.totalEvents, greaterThan(0));
      expect(stats.timeRange.start, start);
      expect(stats.timeRange.end, end);
    });

    test('应该处理空日志的统计', () async {
      await logger.clearLog();

      final stats = logger.getStats();

      expect(stats.totalEvents, 0);
      expect(stats.eventsByType, isEmpty);
      expect(stats.eventsByUser, isEmpty);
      expect(stats.successCount, 0);
      expect(stats.failureCount, 0);
    });
  });

  group('AuditLogger - 事件计数', () {
    setUp(() async {
      await logger.logEvent(_createTestEvent(eventType: 'login'));
      await logger.logEvent(_createTestEvent(eventType: 'login'));
      await logger.logEvent(_createTestEvent(eventType: 'logout'));
    });

    test('应该获取总事件数', () async {
      final count = await logger.getCount();

      expect(count, 3);
    });

    test('应该按事件类型计数', () async {
      final loginCount = await logger.getCount(eventType: 'login');
      final logoutCount = await logger.getCount(eventType: 'logout');

      expect(loginCount, 2);
      expect(logoutCount, 1);
    });

    test('应该返回不存在类型的0计数', () async {
      final count = await logger.getCount(eventType: 'nonexistent');

      expect(count, 0);
    });
  });

  group('AuditLogger - 集成场景', () {
    test('应该支持完整的审计流程', () async {
      // 记录多个相关事件
      await logger.logEvent(AuditEvent(
        id: 'flow_1',
        timestamp: DateTime.now(),
        eventType: 'user_login',
        userId: 'admin',
        action: 'login',
        resource: '/admin',
        context: {'ip': '192.168.1.100'},
        status: AuditEventStatus.success,
      ));

      await logger.logEvent(AuditEvent(
        id: 'flow_2',
        timestamp: DateTime.now(),
        eventType: 'data_modification',
        userId: 'admin',
        action: 'update',
        resource: '/api/config',
        context: {'field': 'max_users', 'old': 100, 'new': 200},
        status: AuditEventStatus.success,
      ));

      await logger.logEvent(AuditEvent(
        id: 'flow_3',
        timestamp: DateTime.now(),
        eventType: 'user_logout',
        userId: 'admin',
        action: 'logout',
        status: AuditEventStatus.success,
      ));

      // 查询用户的所有操作
      final userEvents = await logger.getEvents(userId: 'admin');
      expect(userEvents.length, 3);

      // 搜索配置修改
      final configEvents = await logger.searchEvents('config');
      expect(configEvents.length, greaterThan(0));

      // 获取统计
      final stats = logger.getStats();
      expect(stats.eventsByUser['admin'], 3);
      expect(stats.successCount, 3);

      // 导出
      await logger.exportLog('/tmp/admin_audit.json');
    });

    test('应该处理高频事件记录', () async {
      final events = List.generate(
        100,
        (i) => _createTestEvent(id: 'high_freq_$i'),
      );

      await logger.logEventBatch(events);

      final count = await logger.getCount();
      expect(count, 100);
    });
  });
}
