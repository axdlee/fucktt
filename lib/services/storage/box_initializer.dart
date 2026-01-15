// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'dart:developer';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/user_config_model.dart';
import '../../models/ai_provider_model.dart';
import '../../models/value_template_model.dart';
import '../../models/prompt_template_model.dart';
import '../../models/behavior_log_model.dart';
import '../../models/content_analysis_model.dart';
import '../../models/ai_insight_model.dart';
import '../../models/audit_event_model.dart';

/// Hive Box 初始化器
///
/// 负责并行打开所有数据库Box，减少启动时间
/// 支持延迟打开 (Lazy Opening) - 只在首次需要时才打开 Box
class BoxInitializer {
  // Box 实例（使用 nullable 支持延迟初始化）
  static Box<UserConfigModel>? _userConfigBox;
  static Box<AIProviderModel>? _aiProviderBox;
  static Box<ValueTemplateModel>? _valueTemplateBox;
  static Box<PromptTemplateModel>? _promptTemplateBox;
  static Box<BehaviorLogModel>? _behaviorLogBox;
  static Box<ContentAnalysisResult>? _analysisResultBox;
  static Box<AIInsightModel>? _aiInsightBox;
  static Box<AuditEventModel>? _auditEventBox;

  // 通用数据存储Box
  static Box<dynamic>? _settingsBox;
  static Box<dynamic>? _cacheBox;
  static Box<dynamic>? _blacklistBox;
  static Box<dynamic>? _whitelistBox;

  // Box 初始化状态
  static bool _isLazyMode = false;

  /// 初始化 Box 打开器（设置延迟模式）
  ///
  /// [lazyMode] 如果为 true，则使用延迟打开策略（默认 false）
  static void initialize({bool lazyMode = false}) {
    _isLazyMode = lazyMode;
    log('Box 初始化器已设置: ${lazyMode ? "延迟模式" : "立即模式"}');
  }

  /// 打开数据库Box（并行优化，减少启动时间）
  ///
  /// 非延迟模式：并行打开所有 Box（适用于应用启动）
  /// 延迟模式：仅打开必需的核心 Box，其他 Box 在首次访问时打开
  static Future<void> openBoxes() async {
    log('📦 开始打开 Box...');

    if (_isLazyMode) {
      await _openBoxesLazy();
    } else {
      await _openBoxesEager();
    }

    log('✅ Box 打开完成 (模式: ${_isLazyMode ? "延迟" : "立即"})');
  }

  /// 立即打开所有 Box（原始策略）
  static Future<void> _openBoxesEager() async {
    log('📦 立即模式：并行打开所有 Box...');

    // 并行打开所有Box，大幅降低IO等待时间
    final results = await Future.wait([
      Hive.openBox<UserConfigModel>('user_config'),
      Hive.openBox<AIProviderModel>('ai_providers'),
      Hive.openBox<ValueTemplateModel>('value_templates'),
      Hive.openBox<PromptTemplateModel>('prompt_templates'),
      Hive.openBox<BehaviorLogModel>('behavior_logs'),
      Hive.openBox<ContentAnalysisResult>('analysis_results'),
      Hive.openBox<AIInsightModel>('ai_insights'),
      Hive.openBox<AuditEventModel>('audit_events'),
      Hive.openBox('settings'),
      Hive.openBox('cache'),
      Hive.openBox('blacklist'),
      Hive.openBox('whitelist'),
    ]);

    // 分配到静态变量
    _userConfigBox = results[0] as Box<UserConfigModel>;
    _aiProviderBox = results[1] as Box<AIProviderModel>;
    _valueTemplateBox = results[2] as Box<ValueTemplateModel>;
    _promptTemplateBox = results[3] as Box<PromptTemplateModel>;
    _behaviorLogBox = results[4] as Box<BehaviorLogModel>;
    _analysisResultBox = results[5] as Box<ContentAnalysisResult>;
    _aiInsightBox = results[6] as Box<AIInsightModel>;
    _auditEventBox = results[7] as Box<AuditEventModel>;
    _settingsBox = results[8];
    _cacheBox = results[9];
    _blacklistBox = results[10];
    _whitelistBox = results[11];
  }

  /// 延迟打开 Box（仅打开核心 Box）
  static Future<void> _openBoxesLazy() async {
    log('📦 延迟模式：仅打开核心 Box...');

    // 仅打开启动必需的核心 Box（user_config 和 settings）
    final coreBoxes = await Future.wait([
      Hive.openBox<UserConfigModel>('user_config'),
      Hive.openBox('settings'),
    ]);

    _userConfigBox = coreBoxes[0] as Box<UserConfigModel>;
    _settingsBox = coreBoxes[1];

    log('✅ 核心 Box 打开完成（其他 Box 将在首次访问时延迟打开）');
  }

  /// 延迟打开 AI Provider Box
  static Future<Box<AIProviderModel>> _openAIProviderBox() async {
    if (_aiProviderBox == null) {
      log('📦 延迟打开: ai_providers');
      _aiProviderBox = await Hive.openBox<AIProviderModel>('ai_providers');
    }
    return _aiProviderBox!;
  }

  /// 延迟打开 Value Template Box
  static Future<Box<ValueTemplateModel>> _openValueTemplateBox() async {
    if (_valueTemplateBox == null) {
      log('📦 延迟打开: value_templates');
      _valueTemplateBox =
          await Hive.openBox<ValueTemplateModel>('value_templates');
    }
    return _valueTemplateBox!;
  }

  /// 延迟打开 Prompt Template Box
  static Future<Box<PromptTemplateModel>> _openPromptTemplateBox() async {
    if (_promptTemplateBox == null) {
      log('📦 延迟打开: prompt_templates');
      _promptTemplateBox =
          await Hive.openBox<PromptTemplateModel>('prompt_templates');
    }
    return _promptTemplateBox!;
  }

  /// 延迟打开 Behavior Log Box
  static Future<Box<BehaviorLogModel>> _openBehaviorLogBox() async {
    if (_behaviorLogBox == null) {
      log('📦 延迟打开: behavior_logs');
      _behaviorLogBox = await Hive.openBox<BehaviorLogModel>('behavior_logs');
    }
    return _behaviorLogBox!;
  }

  /// 延迟打开 Analysis Result Box
  static Future<Box<ContentAnalysisResult>> _openAnalysisResultBox() async {
    if (_analysisResultBox == null) {
      log('📦 延迟打开: analysis_results');
      _analysisResultBox =
          await Hive.openBox<ContentAnalysisResult>('analysis_results');
    }
    return _analysisResultBox!;
  }

  /// 延迟打开 AI Insight Box
  static Future<Box<AIInsightModel>> _openAIInsightBox() async {
    if (_aiInsightBox == null) {
      log('📦 延迟打开: ai_insights');
      _aiInsightBox = await Hive.openBox<AIInsightModel>('ai_insights');
    }
    return _aiInsightBox!;
  }

  /// 延迟打开 Audit Event Box
  static Future<Box<AuditEventModel>> _openAuditEventBox() async {
    if (_auditEventBox == null) {
      log('📦 延迟打开: audit_events');
      _auditEventBox = await Hive.openBox<AuditEventModel>('audit_events');
    }
    return _auditEventBox!;
  }

  /// 延迟打开 Cache Box
  static Future<Box<dynamic>> _openCacheBox() async {
    if (_cacheBox == null) {
      log('📦 延迟打开: cache');
      _cacheBox = await Hive.openBox('cache');
    }
    return _cacheBox!;
  }

  /// 延迟打开 Blacklist Box
  static Future<Box<dynamic>> _openBlacklistBox() async {
    if (_blacklistBox == null) {
      log('📦 延迟打开: blacklist');
      _blacklistBox = await Hive.openBox('blacklist');
    }
    return _blacklistBox!;
  }

  /// 延迟打开 Whitelist Box
  static Future<Box<dynamic>> _openWhitelistBox() async {
    if (_whitelistBox == null) {
      log('📦 延迟打开: whitelist');
      _whitelistBox = await Hive.openBox('whitelist');
    }
    return _whitelistBox!;
  }

  /// 预加载特定的 Box（用于优化用户体验）
  ///
  /// 在后台异步打开指定的 Box，下次访问时无需等待
  static Future<void> preloadBox(String boxName) async {
    try {
      switch (boxName) {
        case 'ai_providers':
          await _openAIProviderBox();
          break;
        case 'value_templates':
          await _openValueTemplateBox();
          break;
        case 'prompt_templates':
          await _openPromptTemplateBox();
          break;
        case 'behavior_logs':
          await _openBehaviorLogBox();
          break;
        case 'analysis_results':
          await _openAnalysisResultBox();
          break;
        case 'ai_insights':
          await _openAIInsightBox();
          break;
        case 'audit_events':
          await _openAuditEventBox();
          break;
        case 'cache':
          await _openCacheBox();
          break;
        case 'blacklist':
          await _openBlacklistBox();
          break;
        case 'whitelist':
          await _openWhitelistBox();
          break;
        default:
          log('未知 Box 名称: $boxName');
      }
    } catch (e) {
      log('预加载 Box 失败 ($boxName): $e', level: 900);
    }
  }

  /// Web环境下的Box打开（降级处理）
  static Future<void> openWebBoxes() async {
    log('📦 Web环境下打开 Box...');

    try {
      // 尝试创建最小化的Box
      _settingsBox = await Hive.openBox('settings');
      _cacheBox = await Hive.openBox('cache');

      // 为其他Box创建空的占位符（防止late初始化错误）
      try {
        _userConfigBox = await Hive.openBox<UserConfigModel>('user_config_web');
        _aiProviderBox =
            await Hive.openBox<AIProviderModel>('ai_providers_web');
        _valueTemplateBox =
            await Hive.openBox<ValueTemplateModel>('value_templates_web');
        _promptTemplateBox =
            await Hive.openBox<PromptTemplateModel>('prompt_templates_web');
        _behaviorLogBox =
            await Hive.openBox<BehaviorLogModel>('behavior_logs_web');
        _analysisResultBox =
            await Hive.openBox<ContentAnalysisResult>('analysis_results_web');
        _aiInsightBox = await Hive.openBox<AIInsightModel>('ai_insights_web');
        _auditEventBox =
            await Hive.openBox<AuditEventModel>('audit_events_web');
      } catch (e) {
        log('Web环境下部分数据库无法初始化: $e', level: 900);
      }

      log('✅ Web环境 Box 打开完成');
    } catch (e) {
      log('Web Box 打开失败: $e', level: 1000);
      rethrow;
    }
  }

  /// 关闭所有Box
  static Future<void> closeAllBoxes() async {
    log('📦 开始关闭所有 Box...');

    await _userConfigBox?.close();
    await _aiProviderBox?.close();
    await _valueTemplateBox?.close();
    await _promptTemplateBox?.close();
    await _behaviorLogBox?.close();
    await _analysisResultBox?.close();
    await _aiInsightBox?.close();
    await _auditEventBox?.close();
    await _settingsBox?.close();
    await _cacheBox?.close();
    await _blacklistBox?.close();
    await _whitelistBox?.close();

    // 重置为 null
    _userConfigBox = null;
    _aiProviderBox = null;
    _valueTemplateBox = null;
    _promptTemplateBox = null;
    _behaviorLogBox = null;
    _analysisResultBox = null;
    _aiInsightBox = null;
    _auditEventBox = null;
    _settingsBox = null;
    _cacheBox = null;
    _blacklistBox = null;
    _whitelistBox = null;

    log('✅ 所有 Box 关闭完成');
  }

  // Getter 方法（支持延迟加载）
  static Future<Box<UserConfigModel>> get userConfigBox async {
    // userConfigBox 总是核心 Box，应该在启动时打开
    if (_userConfigBox == null) {
      throw StateError('userConfigBox 未初始化');
    }
    return _userConfigBox!;
  }

  static Future<Box<AIProviderModel>> get aiProviderBox async =>
      _openAIProviderBox();
  static Future<Box<ValueTemplateModel>> get valueTemplateBox async =>
      _openValueTemplateBox();
  static Future<Box<PromptTemplateModel>> get promptTemplateBox async =>
      _openPromptTemplateBox();
  static Future<Box<BehaviorLogModel>> get behaviorLogBox async =>
      _openBehaviorLogBox();
  static Future<Box<ContentAnalysisResult>> get analysisResultBox async =>
      _openAnalysisResultBox();
  static Future<Box<AIInsightModel>> get aiInsightBox async =>
      _openAIInsightBox();
  static Future<Box<AuditEventModel>> get auditEventBox async =>
      _openAuditEventBox();
  static Future<Box<dynamic>> get settingsBox async {
    // settingsBox 总是核心 Box，应该在启动时打开
    if (_settingsBox == null) {
      throw StateError('settingsBox 未初始化');
    }
    return _settingsBox!;
  }

  static Future<Box<dynamic>> get cacheBox async => _openCacheBox();
  static Future<Box<dynamic>> get blacklistBox async => _openBlacklistBox();
  static Future<Box<dynamic>> get whitelistBox async => _openWhitelistBox();

  /// 获取 Box 的同步访问方法（仅在 Box 已打开时使用）
  static bool get isUserConfigBoxOpen => _userConfigBox != null;
  static bool get isSettingsBoxOpen => _settingsBox != null;
  static bool get isAIProviderBoxOpen => _aiProviderBox != null;
  static bool get isValueTemplateBoxOpen => _valueTemplateBox != null;
  static bool get isPromptTemplateBoxOpen => _promptTemplateBox != null;
  static bool get isBehaviorLogBoxOpen => _behaviorLogBox != null;
  static bool get isAnalysisResultBoxOpen => _analysisResultBox != null;
  static bool get isAIInsightBoxOpen => _aiInsightBox != null;
  static bool get isAuditEventBoxOpen => _auditEventBox != null;
  static bool get isCacheBoxOpen => _cacheBox != null;
  static bool get isBlacklistBoxOpen => _blacklistBox != null;
  static bool get isWhitelistBoxOpen => _whitelistBox != null;
}
