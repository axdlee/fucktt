// ignore_for_file: avoid_dynamic_calls, avoid_print, avoid_relative_lib_imports, depend_on_referenced_packages, unnecessary_brace_in_string_interps, unnecessary_string_escapes, valid_regexps, prefer_single_quotes, sort_child_properties_last, use_super_parameters, invalid_literal_use, invalid_assignment, unnecessary_local_variables, prefer_const_literals_to_create_immutables, unnecessary_import, unused_local_variable, uses_await_for_non_async
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// Mock实现用于测试
class MockPathProvider extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async {
    return './test/temp';
  }

  @override
  Future<String?> getApplicationSupportPath() async {
    return './test/app_support';
  }

  @override
  Future<String?> getLibraryPath() async {
    return './test/library';
  }

  @override
  Future<String?> getApplicationDocumentsPath() async {
    return './test/documents';
  }

  @override
  Future<String?> getExternalStoragePath() async {
    return './test/external_storage';
  }

  @override
  Future<List<String>?> getExternalCachePaths() async {
    return ['./test/external_cache'];
  }

  @override
  Future<List<String>?> getExternalStoragePaths({
    StorageDirectory? type,
  }) async {
    return ['./test/external_storage'];
  }

  @override
  Future<String?> getDownloadsPath() async {
    return './test/downloads';
  }
}
