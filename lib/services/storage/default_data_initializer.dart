// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import '../../models/user_config_model.dart';
import '../../models/ai_provider_model.dart';
import '../../models/value_template_model.dart';
import '../../models/prompt_template_model.dart';
import '../../models/app_settings_model.dart';
import '../../models/filter_settings_model.dart';
import '../../models/privacy_settings_model.dart';
import 'box_initializer.dart';

/// 默认数据初始化器
///
/// 负责初始化应用默认数据，包括用户配置、AI提供商、价值观模板和Prompt模板
class DefaultDataInitializer {
  /// 初始化默认数据
  static Future<void> initialize() async {
    log('🔧 开始初始化默认数据...');

    // 注意：不在这里初始化默认数据
    // 原因：测试环境可能不想创建默认数据
    // 默认数据的初始化应该在应用启动时由 StorageService 调用
    // 这里只是一个占位符，实际逻辑移到了 StorageService.init()

    log('⚠️ 默认数据初始化跳过（测试模式）');
  }

  /// 初始化默认用户配置
  // ignore: unused_element
  static Future<void> _initializeDefaultUserConfig() async {
    final defaultConfig = UserConfigModel(
      userId: 'default_user',
      userName: '默认用户',
      appSettings: AppSettings(),
      filterSettings: FilterSettings(),
      privacySettings: PrivacySettings(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      version: '1.0.0',
    );
    final box = await BoxInitializer.userConfigBox;
    await box.put('default', defaultConfig);
    log('✅ 默认用户配置已创建');
  }

  /// 初始化默认AI服务提供商
  // ignore: unused_element
  static Future<void> _initializeDefaultAIProviders() async {
    final providers = [
      AIProviderModel(
        id: 'openai',
        name: 'openai',
        displayName: 'OpenAI',
        baseUrl: 'https://api.openai.com/v1',
        apiKey: '',
        supportedModels: [
          ModelConfig(modelId: 'gpt-3.5-turbo', displayName: 'GPT-3.5 Turbo'),
          ModelConfig(modelId: 'gpt-4', displayName: 'GPT-4'),
          ModelConfig(modelId: 'gpt-4-turbo', displayName: 'GPT-4 Turbo'),
        ],
        enabled: false,
        description: 'OpenAI官方API服务',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        priority: 1,
      ),
      AIProviderModel(
        id: 'deepseek',
        name: 'deepseek',
        displayName: 'DeepSeek',
        baseUrl: 'https://api.deepseek.com/v1',
        apiKey: '',
        supportedModels: [
          ModelConfig(modelId: 'deepseek-chat', displayName: 'DeepSeek Chat'),
          ModelConfig(modelId: 'deepseek-coder', displayName: 'DeepSeek Coder'),
        ],
        enabled: false,
        description: 'DeepSeek AI服务',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        priority: 2,
      ),
    ];

    for (final provider in providers) {
      final box = await BoxInitializer.aiProviderBox;
      await box.put(provider.id, provider);
    }
    log('✅ 默认AI提供商已初始化 (${providers.length}个)');
  }

  /// 初始化默认价值观模板
  // ignore: unused_element
  static Future<void> _initializeDefaultValueTemplates() async {
    final templates = [
      ValueTemplateModel(
        id: 'positive_values',
        name: '正面价值观',
        category: '社会价值',
        description: '包含正能量、积极向上的内容',
        keywords: ['正能量', '积极', '向上', '励志', '感人', '温暖'],
        negativeKeywords: ['负面', '消极', '抱怨', '仇恨'],
        weight: 0.8,
        enabled: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ValueTemplateModel(
        id: 'family_values',
        name: '家庭价值观',
        category: '生活方式',
        description: '重视家庭、亲情、教育的内容',
        keywords: ['家庭', '亲情', '教育', '孩子', '父母', '责任'],
        negativeKeywords: ['家暴', '冷漠', '自私'],
        weight: 0.7,
        enabled: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    for (final template in templates) {
      final box = await BoxInitializer.valueTemplateBox;
      await box.put(template.id, template);
    }
    log('✅ 默认价值观模板已初始化 (${templates.length}个)');
  }

  /// 初始化默认Prompt模板
  // ignore: unused_element
  static Future<void> _initializeDefaultPromptTemplates() async {
    final templates = [
      PromptTemplateModel(
        id: 'content_analysis',
        name: '内容价值观分析',
        category: '内容分析',
        description: '分析内容的价值观倾向和情感色彩',
        template: '''你是一个专业的内容分析师。请分析以下内容的价值观倾向：

内容：{content}
用户价值观偏好：{user_values}

请从以下维度分析：
1. 情感倾向（正面/负面/中性，0-1分）
2. 价值观匹配度（与用户偏好的匹配程度，0-1分）
3. 主要主题标签
4. 风险评估（是否包含不当内容）
5. 推荐操作（显示/警告/屏蔽）

请以JSON格式返回结果。''',
        variables: ['content', 'user_values'],
        function: PromptFunction.contentAnalysis,
        enabled: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      PromptTemplateModel(
        id: 'behavior_analysis',
        name: '用户行为分析',
        category: '行为分析',
        description: '分析用户行为模式，提取价值观偏好',
        template: '''你是一个专业的用户行为分析师。请分析以下用户行为数据：

行为历史：{behavior_history}
时间范围：{time_range}

请分析：
1. 用户主要兴趣偏好
2. 价值观倾向变化
3. 行为模式总结
4. 个性化建议

以JSON格式返回分析结果。''',
        variables: ['behavior_history', 'time_range'],
        function: PromptFunction.behaviorAnalysis,
        enabled: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    for (final template in templates) {
      final box = await BoxInitializer.promptTemplateBox;
      await box.put(template.id, template);
    }
    log('✅ 默认Prompt模板已初始化 (${templates.length}个)');
  }
}
