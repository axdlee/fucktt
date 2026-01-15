// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:developer';

import '../../models/ai_provider_model.dart';
import '../../models/value_template_model.dart';
import '../../models/prompt_template_model.dart';
import '../../models/behavior_log_model.dart';
import '../../models/content_analysis_model.dart';
import '../../models/user_config_model.dart';
import '../../models/app_settings_model.dart';
import '../../models/filter_settings_model.dart';
import '../../models/privacy_settings_model.dart';
import '../../models/enums/user_config_enums.dart';
import '../../models/audit_event_model.dart';

/// 🗂️ Hive 适配器注册器
///
/// 统一管理所有 Hive 模型适配器注册
class HiveAdapterRegistry {
  static final _adapterRegistrations = {
    1: () => Hive.registerAdapter(AIProviderModelAdapter()),
    2: () => Hive.registerAdapter(ModelConfigAdapter()),
    3: () => Hive.registerAdapter(ValueTemplateModelAdapter()),
    4: () => Hive.registerAdapter(UserValuesProfileAdapter()),
    5: () => Hive.registerAdapter(ValueCategoryAdapter()),
    6: () => Hive.registerAdapter(PromptTemplateModelAdapter()),
    7: () => Hive.registerAdapter(PromptFunctionAdapter()),
    8: () => Hive.registerAdapter(PromptExecutionAdapter()),
    9: () => Hive.registerAdapter(BehaviorLogModelAdapter()),
    10: () => Hive.registerAdapter(AuditEventModelAdapter()),
    11: () => Hive.registerAdapter(AuditEventStatusModelAdapter()),
    12: () => Hive.registerAdapter(ContentAnalysisResultAdapter()),
    13: () => Hive.registerAdapter(SentimentAnalysisAdapter()),
    14: () => Hive.registerAdapter(FilterSettingsAdapter()),
    16: () => Hive.registerAdapter(FilterLevelAdapter()),
    17: () => Hive.registerAdapter(PrivacySettingsAdapter()),
    18: () => Hive.registerAdapter(FloatingButtonPositionAdapter()),
    20: () => Hive.registerAdapter(UserConfigModelAdapter()),
    21: () => Hive.registerAdapter(AppSettingsAdapter()),
  };

  /// 注册所有适配器
  static Future<void> registerAllAdapters() async {
    log('🗂️ 开始注册 Hive 适配器...');

    // 先注册枚举类型适配器（这些由Hive内置支持）
    // BehaviorType (typeId: 10), ContentType (typeId: 11), FilterAction (typeId: 14)
    // FilterLevel (typeId: 20), FloatingButtonPosition (typeId: 17)
    // 这些会自动注册，不需要手动注册

    for (final typeId in _adapterRegistrations.keys) {
      final registerFn = _adapterRegistrations[typeId]!;

      if (!Hive.isAdapterRegistered(typeId)) {
        log('注册适配器 $typeId');
        registerFn();
      } else {
        log('适配器 $typeId 已注册');
      }
    }

    log('✅ Hive 适配器注册完成');
  }

  /// 检查适配器是否已注册
  static bool isAdapterRegistered(int typeId) {
    return Hive.isAdapterRegistered(typeId);
  }

  /// 获取注册的适配器数量
  static int get registeredCount {
    return _adapterRegistrations.keys.length;
  }
}
