// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../../models/value_template_model.dart';
import '../../services/storage_service.dart';
import '../../utils/preset_value_templates.dart';

/// 价值观加载器
///
/// 负责从存储加载价值观模板
/// 处理预设模板、自定义模板的加载逻辑
class ValuesLoader {
  /// 加载价值观模板
  Future<List<ValueTemplateModel>> loadTemplates() async {
    final box = await StorageService.valueTemplateBox;
    final loadedTemplates = box.values.toList().cast<ValueTemplateModel>();

    // 如果没有任何模板，加载预设模板
    if (loadedTemplates.isEmpty) {
      return await loadPresetTemplates();
    }

    // 排序模板
    return _sortTemplates(loadedTemplates);
  }

  /// 加载预设价值观模板
  Future<List<ValueTemplateModel>> loadPresetTemplates() async {
    try {
      // 从PresetValueTemplates获取所有预设模板
      final presetTemplates = await PresetValueTemplates.getAllTemplates();
      final box = await StorageService.valueTemplateBox;

      for (final template in presetTemplates) {
        await box.put(template.id, template);
      }

      return presetTemplates;
    } catch (e) {
      // 如果加载失败，创建基础模板
      return createBasicTemplates();
    }
  }

  /// 创建基础模板
  List<ValueTemplateModel> createBasicTemplates() {
    final basicTemplate = ValueTemplateModel(
      id: 'basic_positive',
      name: '正能量',
      category: '社会价值',
      description: '积极向上的正能量内容',
      keywords: ['正能量', '积极', '向上', '阳光', '乐观'],
      negativeKeywords: ['负能量', '消极', '负面', '悲观'],
      weight: 0.8,
      enabled: true,
      isCustom: false,
      priority: 1,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return [basicTemplate];
  }

  /// 排序模板列表
  /// 按分类、优先级和权重排序
  List<ValueTemplateModel> _sortTemplates(
    List<ValueTemplateModel> templateList,
  ) {
    final sortedTemplates = List<ValueTemplateModel>.from(templateList);
    sortedTemplates.sort((a, b) {
      // 首先按分类排序
      final categoryCompare = a.category.compareTo(b.category);
      if (categoryCompare != 0) return categoryCompare;

      // 然后按优先级排序（数值越小优先级越高）
      final priorityCompare = a.priority.compareTo(b.priority);
      if (priorityCompare != 0) return priorityCompare;

      // 最后按权重排序（降序）
      return b.weight.compareTo(a.weight);
    });
    return sortedTemplates;
  }
}
