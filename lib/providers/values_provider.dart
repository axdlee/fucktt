// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../base/provider_base.dart';
import '../models/value_template_model.dart';
import '../models/values_state.dart';
import 'values/values_loader.dart';
import 'values/values_template_manager.dart';
import 'values/values_profile_manager.dart';
import 'values/values_matcher.dart';

/// 价值观管理Provider
///
/// 负责管理用户的价值观模板和偏好设置
/// 使用Hive本地存储，支持离线使用
///
/// 主要功能：
/// - 价值观模板的增删改查
/// - 用户价值观档案管理
/// - 内容与价值观的匹配度计算
/// - 批量导入/导出功能
///
/// 架构说明（2024年12月重构）：
/// - ValuesLoader: 负责模板加载和初始化
/// - ValuesTemplateManager: 负责模板CRUD操作
/// - ValuesProfileManager: 负责用户档案管理
/// - ValuesMatcher: 负责内容匹配和评分
/// - ValuesProvider: 作为协调器，管理状态和对外接口
class ValuesProvider extends ProviderBase<ValuesState> {
  late final ValuesLoader _loader;
  late final ValuesTemplateManager _templateManager;
  late final ValuesProfileManager _profileManager;
  late final ValuesMatcher _matcher;

  ValuesProvider() : super('values_provider') {
    _loader = ValuesLoader();
    _templateManager = ValuesTemplateManager();
    _profileManager = ValuesProfileManager();
    _matcher = ValuesMatcher();
    updateData(const ValuesState());
  }

  @override
  Future<void> fetchDataInternal() async => await initialize();

  bool get isInitialized => data?.isInitialized ?? false;
  List<ValueTemplateModel> get templates => data?.templates ?? [];
  UserValuesProfile? get userProfile => data?.userProfile;
  List<ValueTemplateModel> get enabledTemplates => data?.enabledTemplates ?? [];
  List<ValueTemplateModel> get customTemplates => data?.customTemplates ?? [];
  List<ValueTemplateModel> get presetTemplates => data?.presetTemplates ?? [];
  Map<String, List<ValueTemplateModel>> get templatesByCategory =>
      data?.templatesByCategory ?? {};

  ValueTemplateModel? getTemplate(String templateId) {
    return data?.getTemplate(templateId);
  }

  // ==================== 初始化 ====================

  Future<void> initialize() async {
    if (data?.isInitialized ?? false) return;
    setLoading(true);
    try {
      final loadedTemplates = await _loader.loadTemplates();
      final loadedProfile = await _profileManager.loadUserProfile();
      updateData(data!.copyWith(
        templates: loadedTemplates,
        userProfile: loadedProfile,
        isInitialized: true,
      ));
      clearError();
      notifyListeners();
    } catch (e) {
      setError('价值观系统初始化失败: $e');
    } finally {
      setLoading(false);
    }
  }

  // ==================== 模板管理 ====================

  Future<void> addTemplate(ValueTemplateModel template) async =>
      await _safeTemplateOperation(() async {
        final newTemplates =
            await _templateManager.addTemplate(template, templates);
        updateData(data!.copyWith(templates: newTemplates));
      });

  Future<void> updateTemplate(ValueTemplateModel template) async =>
      await _safeTemplateOperation(() async {
        final newTemplates =
            await _templateManager.updateTemplate(template, templates);
        updateData(data!.copyWith(templates: newTemplates));
      });

  Future<void> removeTemplate(String templateId) async =>
      await _safeTemplateOperation(() async {
        final newTemplates =
            await _templateManager.removeTemplate(templateId, templates);
        updateData(data!.copyWith(templates: newTemplates));
      });

  Future<void> toggleTemplate(String templateId) async {
    final template = getTemplate(templateId);
    if (template != null) {
      await updateTemplate(
        template.copyWith(
            enabled: !template.enabled, updatedAt: DateTime.now()),
      );
    }
  }

  Future<void> setTemplateWeight(String templateId, double weight) async {
    final template = getTemplate(templateId);
    if (template != null) {
      await updateTemplate(
        template.copyWith(
            weight: weight.clamp(0.0, 1.0), updatedAt: DateTime.now()),
      );
    }
  }

  ValueTemplateModel createCustomTemplate({
    required String name,
    required String category,
    required String description,
    List<String> keywords = const [],
    List<String> negativeKeywords = const [],
    double weight = 0.5,
  }) {
    return _templateManager.createCustomTemplate(
      name: name,
      category: category,
      description: description,
      keywords: keywords,
      negativeKeywords: negativeKeywords,
      weight: weight,
    );
  }

  Future<void> importTemplates(
          List<ValueTemplateModel> importTemplatesList) async =>
      await _safeTemplateOperation(() async {
        final newTemplates =
            await _templateManager.importTemplates(importTemplatesList);
        updateData(data!.copyWith(templates: newTemplates));
      });

  Future<void> resetToDefaults() async =>
      await _safeTemplateOperation(() async {
        final remainingTemplates =
            await _templateManager.resetToDefaults(templates);
        final defaultProfile = _profileManager.createDefaultProfile();
        updateData(data!.copyWith(
          templates: remainingTemplates,
          userProfile: defaultProfile,
        ));
      });

  // ==================== 用户档案管理 ====================

  void _updateProfile(UserValuesProfile newProfile) {
    if (userProfile != null) {
      updateData(data!.copyWith(userProfile: newProfile));
      notifyListeners();
    }
  }

  Future<void> updateUserWeight(String templateId, double weight) async {
    if (userProfile != null) {
      final newProfile =
          _profileManager.updateUserWeight(userProfile!, templateId, weight);
      _updateProfile(newProfile);
    }
  }

  Future<void> addBlacklistKeyword(String keyword) async {
    if (userProfile != null) {
      final newProfile =
          await _profileManager.addBlacklistKeyword(userProfile!, keyword);
      _updateProfile(newProfile);
    }
  }

  Future<void> removeBlacklistKeyword(String keyword) async {
    if (userProfile != null) {
      final newProfile =
          await _profileManager.removeBlacklistKeyword(userProfile!, keyword);
      _updateProfile(newProfile);
    }
  }

  Future<void> addWhitelistKeyword(String keyword) async {
    if (userProfile != null) {
      final newProfile =
          await _profileManager.addWhitelistKeyword(userProfile!, keyword);
      _updateProfile(newProfile);
    }
  }

  Future<void> removeWhitelistKeyword(String keyword) async {
    if (userProfile != null) {
      final newProfile =
          await _profileManager.removeWhitelistKeyword(userProfile!, keyword);
      _updateProfile(newProfile);
    }
  }

  // ==================== 内容匹配 ====================

  double calculateMatchScore(String content,
          {Map<String, double>? customWeights}) =>
      _matcher.calculateMatchScore(content, templates, userProfile,
          customWeights: customWeights);

  Map<String, dynamic> getValueAnalysisReport() =>
      _matcher.getValueAnalysisReport(templates, userProfile);

  // ==================== 导入导出 ====================

  Map<String, dynamic> exportValues() => {
        'templates': _templateManager.exportTemplates(templates),
        'userProfile': _profileManager.exportProfile(userProfile),
        'exportTime': DateTime.now().toIso8601String(),
        'version': '1.0.0',
      };

  Future<bool> importValues(Map<String, dynamic> configData) async {
    setLoading(true);
    try {
      final success = await _templateManager.importValuesConfig(configData);
      if (success) {
        final templatesList = (configData['templates'] as List)
            .map((json) => ValueTemplateModel.fromJson(json))
            .toList();
        updateData(data!.copyWith(templates: templatesList));
      }
      final profile = _profileManager.importProfileFromConfig(configData);
      if (profile != null) {
        updateData(data!.copyWith(userProfile: profile));
      }
      clearError();
      notifyListeners();
      return true;
    } catch (e) {
      setError('导入价值观配置失败: $e');
      await _reloadTemplates();
      return false;
    } finally {
      setLoading(false);
    }
  }

  // ==================== 私有辅助方法 ====================

  Future<void> _safeTemplateOperation(Future<void> Function() operation) async {
    setLoading(true);
    try {
      await operation();
      clearError();
      notifyListeners();
    } catch (e) {
      setError('操作失败: $e');
      await _reloadTemplates();
    } finally {
      setLoading(false);
    }
  }

  Future<void> _reloadTemplates() async {
    try {
      final loadedTemplates = await _loader.loadTemplates();
      updateData(data!.copyWith(templates: loadedTemplates));
    } catch (e) {
      // 静默失败，避免循环错误
    }
  }
}
