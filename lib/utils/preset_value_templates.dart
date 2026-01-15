// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/value_template_model.dart';

/// 预设价值观模板库
/// 从 JSON 文件加载预设的价值观模板，用户可以直接使用或作为参考
class PresetValueTemplates {
  static List<ValueTemplateModel>? _cachedTemplates;

  /// 获取所有预设价值观模板
  static Future<List<ValueTemplateModel>> getAllTemplates() async {
    if (_cachedTemplates != null) {
      return _cachedTemplates!;
    }

    try {
      final jsonString = await rootBundle.loadString(
        'assets/data/preset_value_templates.json',
      );
      final Map<String, dynamic> json = jsonDecode(jsonString);
      final List<dynamic> templatesJson = json['templates'] as List<dynamic>;

      _cachedTemplates = templatesJson
          .map((json) =>
              ValueTemplateModel.fromJson(json as Map<String, dynamic>))
          .toList();

      return _cachedTemplates!;
    } catch (e) {
      // 如果加载失败，返回空列表
      return [];
    }
  }

  /// 获取所有预设价值观模板（同步版本，使用缓存）
  static List<ValueTemplateModel> getAllTemplatesSync() {
    return _cachedTemplates ?? [];
  }

  /// 按分类获取预设模板
  static Future<Map<String, List<ValueTemplateModel>>>
      getTemplatesByCategory() async {
    final allTemplates = await getAllTemplates();
    final categorized = <String, List<ValueTemplateModel>>{};

    for (final template in allTemplates) {
      categorized.putIfAbsent(template.category, () => []).add(template);
    }

    return categorized;
  }

  /// 按分类获取预设模板（同步版本，使用缓存）
  static Map<String, List<ValueTemplateModel>> getTemplatesByCategorySync() {
    final allTemplates = getAllTemplatesSync();
    final categorized = <String, List<ValueTemplateModel>>{};

    for (final template in allTemplates) {
      categorized.putIfAbsent(template.category, () => []).add(template);
    }

    return categorized;
  }

  /// 根据ID获取模板
  static Future<ValueTemplateModel?> getTemplateById(String id) async {
    final templates = await getAllTemplates();
    try {
      return templates.firstWhere((template) => template.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 根据ID获取模板（同步版本，使用缓存）
  static ValueTemplateModel? getTemplateByIdSync(String id) {
    final templates = getAllTemplatesSync();
    try {
      return templates.firstWhere((template) => template.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 清除缓存（用于测试或刷新数据）
  static void clearCache() {
    _cachedTemplates = null;
  }
}
