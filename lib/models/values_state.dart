// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'value_template_model.dart';

/// 价值观状态模型
///
/// 封装ValuesProvider的所有状态数据
class ValuesState {
  final List<ValueTemplateModel> templates;
  final UserValuesProfile? userProfile;
  final bool isInitialized;

  const ValuesState({
    this.templates = const [],
    this.userProfile,
    this.isInitialized = false,
  });

  /// 获取所有模板
  List<ValueTemplateModel> get allTemplates => templates;

  /// 获取启用的模板
  List<ValueTemplateModel> get enabledTemplates =>
      templates.where((template) => template.enabled).toList();

  /// 获取自定义模板
  List<ValueTemplateModel> get customTemplates =>
      templates.where((template) => template.isCustom).toList();

  /// 获取预设模板
  List<ValueTemplateModel> get presetTemplates =>
      templates.where((template) => !template.isCustom).toList();

  /// 按分类获取模板
  Map<String, List<ValueTemplateModel>> get templatesByCategory {
    final grouped = <String, List<ValueTemplateModel>>{};
    for (final template in templates) {
      grouped.putIfAbsent(template.category, () => []).add(template);
    }
    return grouped;
  }

  /// 获取模板
  ValueTemplateModel? getTemplate(String templateId) {
    try {
      return templates.firstWhere((template) => template.id == templateId);
    } catch (e) {
      return null;
    }
  }

  /// 复制并更新部分状态
  ValuesState copyWith({
    List<ValueTemplateModel>? templates,
    UserValuesProfile? userProfile,
    bool? isInitialized,
  }) {
    return ValuesState(
      templates: templates ?? this.templates,
      userProfile: userProfile ?? this.userProfile,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }

  @override
  String toString() {
    return 'ValuesState('
        'templates: ${templates.length}, '
        'isInitialized: $isInitialized, '
        'hasUserProfile: ${userProfile != null})';
  }
}
