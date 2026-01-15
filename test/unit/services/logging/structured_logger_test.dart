// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter_test/flutter_test.dart';
import 'package:value_filter/services/logging/structured_logger.dart';
import 'package:value_filter/abstract/i_structured_logger.dart';

/// T084: StructuredLogger 单元测试
///
/// 测试覆盖率目标：>90%
void main() {
  late StructuredLogger logger;

  setUp(() {
    logger = StructuredLogger();
  });

  group('StructuredLogger - 基础功能', () {
    test('应该正确初始化', () {
      expect(logger.minLevel, LogLevel.debug);
      expect(logger.format, LogFormat.json);
      expect(logger.enableRemote, true);
      expect(logger.bufferSize, 0);
    });

    test('应该支持自定义初始化参数', () {
      final customLogger = StructuredLogger(
        minLevel: LogLevel.warning,
        format: LogFormat.pretty,
        enableRemote: false,
        loggerName: 'CustomLogger',
      );

      expect(customLogger.minLevel, LogLevel.warning);
      expect(customLogger.format, LogFormat.pretty);
      expect(customLogger.enableRemote, false);
    });

    test('应该设置日志级别', () {
      logger.setLevel(LogLevel.error);

      expect(logger.minLevel, LogLevel.error);
    });

    test('应该设置日志格式', () {
      logger.setFormat(LogFormat.text);

      expect(logger.format, LogFormat.text);
    });

    test('应该设置远程上报开关', () {
      logger.setRemoteEnabled(false);

      expect(logger.enableRemote, false);
    });
  });

  group('StructuredLogger - 日志记录', () {
    test('应该记录debug日志', () {
      logger.debug('Debug message');

      expect(logger.bufferSize, 1);
      final logs = logger.search(const LogFilter(minLevel: LogLevel.debug));
      expect(logs.length, 1);
      expect(logs.first.level, LogLevel.debug);
      expect(logs.first.message, 'Debug message');
    });

    test('应该记录info日志', () {
      logger.info('Info message');

      expect(logger.bufferSize, 1);
      final logs = logger.search(const LogFilter(minLevel: LogLevel.info));
      expect(logs.first.level, LogLevel.info);
      expect(logs.first.message, 'Info message');
    });

    test('应该记录warning日志', () {
      logger.warn('Warning message');

      expect(logger.bufferSize, 1);
      final logs = logger.search(const LogFilter(minLevel: LogLevel.warning));
      expect(logs.first.level, LogLevel.warning);
      expect(logs.first.message, 'Warning message');
    });

    test('应该记录error日志', () {
      logger.error('Error message');

      expect(logger.bufferSize, 1);
      final logs = logger.search(const LogFilter(minLevel: LogLevel.error));
      expect(logs.first.level, LogLevel.error);
      expect(logs.first.message, 'Error message');
    });

    test('应该记录fatal日志', () {
      logger.fatal('Fatal message');

      expect(logger.bufferSize, 1);
      final logs = logger.search(const LogFilter(minLevel: LogLevel.fatal));
      expect(logs.first.level, LogLevel.fatal);
      expect(logs.first.message, 'Fatal message');
    });

    test('应该支持带context的日志', () {
      logger.info('Info with context', context: {'key': 'value', 'count': 42});

      final logs = logger.search(const LogFilter());
      expect(logs.first.context?['key'], 'value');
      expect(logs.first.context?['count'], 42);
    });

    test('应该支持带tags的日志', () {
      logger.info('Info with tags', tags: {'env': 'test', 'version': '1.0'});

      final logs = logger.search(const LogFilter());
      expect(logs.first.tags?['env'], 'test');
      expect(logs.first.tags?['version'], '1.0');
    });

    test('应该支持带stackTrace的日志', () {
      final stackTrace = StackTrace.current;
      logger.error('Error with stack trace', stackTrace: stackTrace);

      final logs = logger.search(const LogFilter());
      expect(logs.first.stackTrace, stackTrace);
    });

    test('应该支持带error对象的日志', () {
      final error = Exception('Test exception');
      logger.error('Error with exception', error: error);

      final logs = logger.search(const LogFilter());
      expect(logs.first.message, 'Error with exception');
    });
  });

  group('StructuredLogger - 日志级别过滤', () {
    test('应该根据最小级别过滤日志', () {
      logger.setLevel(LogLevel.warning);

      logger.debug('Should not be logged');
      logger.info('Should not be logged');
      logger.warn('Should be logged');
      logger.error('Should be logged');

      expect(logger.bufferSize, 2);
    });

    test('应该记录等于最小级别的日志', () {
      logger.setLevel(LogLevel.info);

      logger.info('Should be logged');

      expect(logger.bufferSize, 1);
    });

    test('应该记录高于最小级别的日志', () {
      logger.setLevel(LogLevel.debug);

      logger.debug('Debug');
      logger.info('Info');
      logger.warn('Warning');
      logger.error('Error');
      logger.fatal('Fatal');

      expect(logger.bufferSize, 5);
    });
  });

  group('StructuredLogger - 日志搜索', () {
    setUp(() {
      logger.debug('Debug message');
      logger.info('Info message');
      logger.warn('Warning message');
      logger.error('Error message');
    });

    test('应该搜索所有日志', () {
      final logs = logger.search(const LogFilter());

      expect(logs.length, 4);
    });

    test('应该按最小级别搜索', () {
      final logs = logger.search(const LogFilter(minLevel: LogLevel.warning));

      expect(logs.length, 2);
      expect(
          logs.every((log) =>
              log.level == LogLevel.warning ||
              log.level == LogLevel.error ||
              log.level == LogLevel.fatal),
          true);
    });

    test('应该按最大级别搜索', () {
      final logs = logger.search(const LogFilter(maxLevel: LogLevel.info));

      expect(logs.length, 2);
      expect(
          logs.every((log) =>
              log.level == LogLevel.debug || log.level == LogLevel.info),
          true);
    });

    test('应该按时间范围搜索', () {
      final now = DateTime.now();
      final before = now.subtract(const Duration(seconds: 1));
      final after = now.add(const Duration(seconds: 1));

      logger.info('New message');

      final logs = logger.search(LogFilter(start: before, end: after));

      expect(logs.length, greaterThan(0));
    });

    test('应该按logger名称搜索', () {
      final customLogger = StructuredLogger(loggerName: 'TestLogger');
      customLogger.info('Test message');

      final logs =
          customLogger.search(const LogFilter(loggerName: 'TestLogger'));

      expect(logs.length, 1);
      expect(logs.first.loggerName, 'TestLogger');
    });

    test('应该按tags搜索', () {
      logger.info('Tagged message', tags: {'env': 'test'});

      final logs = logger.search(const LogFilter(tags: {'env': 'test'}));

      expect(logs.length, 1);
      expect(logs.first.tags?['env'], 'test');
    });

    test('应该按消息模式搜索', () {
      logger.info('Test 123');
      logger.info('Test 456');
      logger.info('Other message');

      final logs = logger.search(const LogFilter(messagePattern: r'Test \d+'));

      expect(logs.length, 2);
    });

    test('应该支持组合过滤条件', () {
      final now = DateTime.now();
      logger.info('Combo test', tags: {'type': 'test'});

      final logs = logger.search(LogFilter(
        minLevel: LogLevel.info,
        start: now.subtract(const Duration(seconds: 1)),
        tags: {'type': 'test'},
      ));

      expect(logs.length, 1);
    });
  });

  group('StructuredLogger - 日志清理', () {
    setUp(() {
      logger.info('Message 1');
      logger.info('Message 2');
      logger.info('Message 3');
    });

    test('应该清空所有日志', () {
      final cleared = logger.clear();

      expect(cleared, 3);
      expect(logger.bufferSize, 0);
    });

    test('应该按时间清理日志', () async {
      final cutoff = DateTime.now();

      await Future.delayed(const Duration(milliseconds: 10));
      logger.info('New message');

      final cleared = logger.clear(before: cutoff);

      expect(cleared, 3);
      expect(logger.bufferSize, 1);
    });
  });

  group('StructuredLogger - 日志计数', () {
    test('应该返回总日志数', () {
      logger.info('Message 1');
      logger.info('Message 2');
      logger.error('Error 1');

      final count = logger.getCount();

      expect(count, 3);
    });

    test('应该返回过滤后的日志数', () {
      logger.debug('Debug');
      logger.info('Info');
      logger.error('Error');

      final count =
          logger.getCount(filter: const LogFilter(minLevel: LogLevel.error));

      expect(count, 1);
    });

    test('应该返回空日志数', () {
      final count = logger.getCount();

      expect(count, 0);
    });
  });

  group('StructuredLogger - 日志导出', () {
    setUp(() {
      logger.info('Export test 1');
      logger.error('Export test 2');
    });

    test('应该导出为JSON格式', () async {
      await logger.exportLog('/tmp/test.json', format: LogExportFormat.json);

      // 导出应该成功完成
    });

    test('应该导出为CSV格式', () async {
      await logger.exportLog('/tmp/test.csv', format: LogExportFormat.csv);

      // 导出应该成功完成
    });

    test('应该导出为文本格式', () async {
      await logger.exportLog('/tmp/test.txt', format: LogExportFormat.text);

      // 导出应该成功完成
    });

    test('应该默认导出为JSON', () async {
      await logger.exportLog('/tmp/test-default.log');

      // 导出应该成功完成
    });
  });

  group('StructuredLogger - 日志条目', () {
    test('应该生成唯一ID', () {
      logger.info('Message 1');
      logger.info('Message 2');
      logger.info('Message 3');

      final logs = logger.search(const LogFilter());
      final ids = logs.map((log) => log.id).toSet();

      expect(ids.length, 3); // 所有ID都应该是唯一的
    });

    test('应该记录时间戳', () {
      final before = DateTime.now();
      logger.info('Timestamped message');
      final after = DateTime.now();

      final logs = logger.search(const LogFilter());
      final timestamp = logs.first.timestamp;

      expect(
          timestamp.isAfter(before.subtract(const Duration(seconds: 1))), true);
      expect(timestamp.isBefore(after.add(const Duration(seconds: 1))), true);
    });

    test('应该保存完整日志条目信息', () {
      final context = {'key': 'value'};
      final tags = {'env': 'test'};
      final stackTrace = StackTrace.current;

      logger.info(
        'Complete entry',
        context: context,
        tags: tags,
        stackTrace: stackTrace,
      );

      final logs = logger.search(const LogFilter());
      final entry = logs.first;

      expect(entry.message, 'Complete entry');
      expect(entry.level, LogLevel.info);
      expect(entry.context, context);
      expect(entry.tags, tags);
      expect(entry.stackTrace, stackTrace);
      expect(entry.loggerName, 'StructuredLogger');
    });
  });
}
