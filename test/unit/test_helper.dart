// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:path/path.dart' as p;
import 'dart:io';
import 'package:value_filter/models/audit_event_model.dart';

/// 测试环境配置辅助类
class TestHelper {
  static const String _testDatabasePath = '.test_hive';
  static bool _isInitialized = false;
  static bool _adaptersRegistered = false;

  /// 设置测试环境（仅初始化一次）
  static Future<void> setUpTestEnvironment() async {
    if (_isInitialized) return;

    // 注册Hive adapters（仅注册一次）
    if (!_adaptersRegistered) {
      Hive.registerAdapter(AuditEventModelAdapter());
      Hive.registerAdapter(AuditEventStatusModelAdapter());
      _adaptersRegistered = true;
    }

    // 初始化Hive，使用内存存储（单元测试）或临时目录（集成测试）
    final testPath = p.join(Directory.current.path, _testDatabasePath);

    // 清理旧的测试数据
    final testDir = Directory(testPath);
    if (await testDir.exists()) {
      await testDir.delete(recursive: true);
    }
    await testDir.create();

    Hive.init(testPath);
    _isInitialized = true;
  }

  /// 清理测试环境
  static Future<void> tearDownTestEnvironment() async {
    // 关闭所有Hive box
    await Hive.close();

    // 删除测试数据库目录
    final testDir = Directory(_testDatabasePath);
    if (await testDir.exists()) {
      await testDir.delete(recursive: true);
    }

    _isInitialized = false;
  }

  /// 创建临时测试目录
  static String getTemporaryTestDirectory() {
    return Directory.systemTemp.createTempSync('test_').path;
  }
}
