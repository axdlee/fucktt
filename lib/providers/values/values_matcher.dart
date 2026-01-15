// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../../models/value_template_model.dart';

/// 价值观内容匹配器
///
/// 负责计算内容与价值观模板的匹配度
/// 支持关键词匹配、黑白名单过滤、权重计算等功能
class ValuesMatcher {
  /// 计算内容与用户价值观的匹配度
  ///
  /// [content] 要分析的内容
  /// [templates] 价值观模板列表
  /// [userProfile] 用户价值观档案
  /// [customWeights] 自定义权重（可选）
  ///
  /// 返回值：0.0-1.0 之间的匹配度分数
  double calculateMatchScore(
    String content,
    List<ValueTemplateModel> templates,
    UserValuesProfile? userProfile, {
    Map<String, double>? customWeights,
  }) {
    if (templates.isEmpty) return 0.5; // 默认中性分数

    // 只处理启用的模板
    final enabledTemplates = templates.where((t) => t.enabled).toList();
    if (enabledTemplates.isEmpty) return 0.5;

    double totalScore = 0.0;
    double totalWeight = 0.0;

    for (final template in enabledTemplates) {
      final templateWeight = customWeights?[template.id] ??
          userProfile?.templateWeights[template.id] ??
          template.weight;

      // 计算关键词匹配分数
      final double matchScore = _calculateKeywordMatch(content, template);

      totalScore += matchScore * templateWeight;
      totalWeight += templateWeight;
    }

    if (totalWeight == 0) return 0.5;

    double finalScore = totalScore / totalWeight;

    // 检查黑白名单
    finalScore = _applyBlackWhiteList(content, finalScore, userProfile);

    return finalScore.clamp(0.0, 1.0);
  }

  /// 计算关键词匹配分数
  ///
  /// [content] 要分析的内容
  /// [template] 价值观模板
  ///
  /// 返回值：0.0-1.0 之间的匹配度分数
  double _calculateKeywordMatch(
    String content,
    ValueTemplateModel template,
  ) {
    final contentLower = content.toLowerCase();
    double positiveMatch = 0.0;
    double negativeMatch = 0.0;

    // 正面关键词匹配
    for (final keyword in template.keywords) {
      if (contentLower.contains(keyword.toLowerCase())) {
        positiveMatch += 1.0;
      }
    }

    // 负面关键词匹配
    for (final keyword in template.negativeKeywords) {
      if (contentLower.contains(keyword.toLowerCase())) {
        negativeMatch += 1.0;
      }
    }

    if (template.keywords.isEmpty && template.negativeKeywords.isEmpty) {
      return 0.5; // 中性分数
    }

    // 计算匹配分数
    final totalKeywords =
        template.keywords.length + template.negativeKeywords.length;
    final score = (positiveMatch - negativeMatch) / totalKeywords;

    // 转换为0-1分数
    return (score + 1.0) / 2.0;
  }

  /// 应用黑白名单规则
  ///
  /// [content] 要分析的内容
  /// [baseScore] 基础匹配分数
  /// [userProfile] 用户价值观档案
  ///
  /// 返回值：应用黑白名单后的分数
  /// - 黑名单匹配：返回 0.0
  /// - 白名单匹配：返回 1.0
  /// - 无匹配：返回原始分数
  double _applyBlackWhiteList(
    String content,
    double baseScore,
    UserValuesProfile? userProfile,
  ) {
    if (userProfile == null) return baseScore;

    final contentLower = content.toLowerCase();

    // 检查黑名单
    for (final keyword in userProfile.blacklist) {
      if (contentLower.contains(keyword.toLowerCase())) {
        return 0.0; // 强制为最低分
      }
    }

    // 检查白名单
    for (final keyword in userProfile.whitelist) {
      if (contentLower.contains(keyword.toLowerCase())) {
        return 1.0; // 强制为最高分
      }
    }

    return baseScore;
  }

  /// 获取价值观分析报告
  ///
  /// [templates] 价值观模板列表
  /// [userProfile] 用户价值观档案
  ///
  /// 返回：包含统计信息的Map
  Map<String, dynamic> getValueAnalysisReport(
    List<ValueTemplateModel> templates,
    UserValuesProfile? userProfile,
  ) {
    final enabledTemplates = templates.where((t) => t.enabled).toList();
    final enabledCount = enabledTemplates.length;
    final customCount = templates.where((t) => t.isCustom).toList().length;
    final presetCount = templates.where((t) => !t.isCustom).toList().length;

    // 按分类统计
    final categoryCount = <String, List<ValueTemplateModel>>{};
    for (final template in templates) {
      if (!categoryCount.containsKey(template.category)) {
        categoryCount[template.category] = [];
      }
      categoryCount[template.category]!.add(template);
    }

    // 计算权重分布
    final weightDistribution = <String, double>{};
    for (final template in enabledTemplates) {
      final weight =
          userProfile?.templateWeights[template.id] ?? template.weight;
      weightDistribution[template.category] =
          (weightDistribution[template.category] ?? 0.0) + weight;
    }

    return {
      'totalTemplates': templates.length,
      'enabledTemplates': enabledCount,
      'disabledTemplates': templates.length - enabledCount,
      'customTemplates': customCount,
      'presetTemplates': presetCount,
      'categories': categoryCount.length,
      'weightDistribution': weightDistribution,
      'blacklistKeywords': userProfile?.blacklist.length ?? 0,
      'whitelistKeywords': userProfile?.whitelist.length ?? 0,
      'lastUpdated': userProfile?.updatedAt.toIso8601String(),
    };
  }
}
