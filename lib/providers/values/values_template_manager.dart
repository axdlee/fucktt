// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../../models/value_template_model.dart';
import '../../services/storage_service.dart';

/// 价值观模板管理器
///
/// 负责价值观模板的增删改查和排序操作
/// 提供内存优化的批量操作，减少IO次数
class ValuesTemplateManager {
  /// 添加价值观模板
  ///
  /// 性能优化：
  /// - 直接在内存中添加模板（O(1)操作）
  /// - 避免重新加载所有模板数据（减少IO操作）
  /// - 仅对新增模板进行局部排序，提升性能
  Future<List<ValueTemplateModel>> addTemplate(
    ValueTemplateModel template,
    List<ValueTemplateModel> currentTemplates,
  ) async {
    final box = await StorageService.valueTemplateBox;
    await box.put(template.id, template);

    // 优化：直接在内存中添加模板并重新排序，避免重新加载所有数据
    final newTemplates = List<ValueTemplateModel>.from(currentTemplates)
      ..add(template);
    _sortTemplates(newTemplates);
    return newTemplates;
  }

  /// 更新价值观模板
  ///
  /// 性能优化：
  /// - 内存中直接查找并更新模板（O(n)查找，O(1)更新）
  /// - 避免重新从数据库加载所有数据
  /// - 局部重新排序，减少不必要的排序开销
  Future<List<ValueTemplateModel>> updateTemplate(
    ValueTemplateModel template,
    List<ValueTemplateModel> currentTemplates,
  ) async {
    final updatedTemplate = template.copyWith(
      updatedAt: DateTime.now(),
    );

    final box = await StorageService.valueTemplateBox;
    await box.put(updatedTemplate.id, updatedTemplate);

    // 优化：直接在内存中更新模板并重新排序，避免重新加载所有数据
    final newTemplates = List<ValueTemplateModel>.from(currentTemplates);
    final index = newTemplates.indexWhere((t) => t.id == updatedTemplate.id);
    if (index != -1) {
      newTemplates[index] = updatedTemplate;
      _sortTemplates(newTemplates);
    } else {
      // 如果找不到模板（可能是新加的），添加并排序
      newTemplates.add(updatedTemplate);
      _sortTemplates(newTemplates);
    }

    return newTemplates;
  }

  /// 删除价值观模板
  ///
  /// 性能优化：
  /// - 直接在内存中删除模板（O(n)查找 + O(1)删除）
  /// - 避免重新加载所有剩余模板数据
  /// - 保持内存数据与存储数据同步
  Future<List<ValueTemplateModel>> removeTemplate(
    String templateId,
    List<ValueTemplateModel> currentTemplates,
  ) async {
    final box = await StorageService.valueTemplateBox;
    await box.delete(templateId);

    // 优化：直接从内存中删除模板，避免重新加载所有数据
    final newTemplates = currentTemplates
        .where((template) => template.id != templateId)
        .toList();
    return newTemplates;
  }

  /// 批量导入模板
  ///
  /// 性能优化：
  /// - 批量操作：一次性处理所有模板，减少数据库交互次数
  /// - 内存直接更新：清空并重新填充内存数据，避免逐个操作
  /// - 统一排序：一次性对所有模板进行排序，提升批量操作效率
  Future<List<ValueTemplateModel>> importTemplates(
    List<ValueTemplateModel> importTemplatesList,
  ) async {
    final box = await StorageService.valueTemplateBox;

    // 优化：批量导入，然后直接更新内存中的数据
    for (final template in importTemplatesList) {
      await box.put(template.id, template);
    }

    // 直接更新内存中的模板列表，避免重新加载所有数据
    final sortedTemplates = List<ValueTemplateModel>.from(importTemplatesList);
    _sortTemplates(sortedTemplates);
    return sortedTemplates;
  }

  /// 重置为默认设置（删除自定义模板）
  Future<List<ValueTemplateModel>> resetToDefaults(
    List<ValueTemplateModel> currentTemplates,
  ) async {
    final box = await StorageService.valueTemplateBox;

    // 清除所有自定义模板
    final keysToDelete = <String>[];
    for (final template in currentTemplates) {
      if (template.isCustom) {
        keysToDelete.add(template.id);
      }
    }

    for (final key in keysToDelete) {
      await box.delete(key);
    }

    // 优化：从内存中过滤掉已删除的自定义模板
    final remainingTemplates =
        currentTemplates.where((template) => !template.isCustom).toList();
    return remainingTemplates;
  }

  /// 导入价值观配置（完整配置）
  Future<bool> importValuesConfig(
    Map<String, dynamic> configData,
  ) async {
    try {
      if (configData.containsKey('templates')) {
        final templatesList = (configData['templates'] as List)
            .map((json) => ValueTemplateModel.fromJson(json))
            .toList();

        final box = await StorageService.valueTemplateBox;
        await box.clear();

        for (final template in templatesList) {
          await box.put(template.id, template);
        }

        // 返回未排序的模板列表，由调用方决定是否需要排序
        return templatesList.isNotEmpty;
      }
      return false;
    } catch (e) {
      throw Exception('导入价值观模板失败: $e');
    }
  }

  /// 创建自定义价值观模板
  ValueTemplateModel createCustomTemplate({
    required String name,
    required String category,
    required String description,
    List<String> keywords = const [],
    List<String> negativeKeywords = const [],
    double weight = 0.5,
  }) {
    return ValueTemplateModel(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      category: category,
      description: description,
      keywords: keywords,
      negativeKeywords: negativeKeywords,
      weight: weight,
      enabled: true,
      isCustom: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// 排序模板列表
  /// 按分类、优先级和权重排序
  ///
  /// 性能优化：统一排序逻辑，避免在多个地方重复实现排序算法
  /// 使用高效的Dart排序算法，时间复杂度O(n log n)
  void _sortTemplates(List<ValueTemplateModel> templateList) {
    templateList.sort((a, b) {
      // 首先按分类排序
      final categoryCompare = a.category.compareTo(b.category);
      if (categoryCompare != 0) return categoryCompare;

      // 然后按优先级排序（数值越小优先级越高）
      final priorityCompare = a.priority.compareTo(b.priority);
      if (priorityCompare != 0) return priorityCompare;

      // 最后按权重排序（降序）
      return b.weight.compareTo(a.weight);
    });
  }

  /// 导出模板列表为JSON格式
  List<Map<String, dynamic>> exportTemplates(
    List<ValueTemplateModel> templates,
  ) {
    return templates.map((t) => t.toJson()).toList();
  }
}
