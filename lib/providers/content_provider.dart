// ignore_for_file: avoid_dynamic_calls
// ignore_for_file: prefer_const_declarations
import 'dart:developer';
import '../models/content_state.dart';
import '../models/behavior_log_model.dart';
import '../models/content_analysis_model.dart';
import '../models/behavior_types.dart';
import '../models/behavior_enums.dart';
import '../services/storage_service.dart';
import '../base/provider_base.dart';
import '../providers/ai_provider.dart';
import '../providers/values_provider.dart';
import 'content/content_analysis_helper.dart';
import 'content/content_analysis_prompt.dart' as prompts;

class ContentProvider extends ProviderBase<ContentState> {
  ContentProvider() : super('content_provider') {
    final initState = const ContentState(
      analysisHistory: [],
      recentBehaviors: [],
      isAnalyzing: false,
      isInitialized: false,
      totalAnalyzed: 0,
      totalBlocked: 0,
      totalWarned: 0,
      categoryStats: {},
    );
    updateData(initState);
  }

  List<ContentAnalysisResult> get analysisHistory =>
      data?.analysisHistory ?? [];
  List<BehaviorLogModel> get recentBehaviors => data?.recentBehaviors ?? [];
  bool get isAnalyzing => data?.isAnalyzing ?? false;
  bool get isInitialized => data?.isInitialized ?? false;
  int get totalAnalyzed => data?.totalAnalyzed ?? 0;
  int get totalBlocked => data?.totalBlocked ?? 0;
  int get totalWarned => data?.totalWarned ?? 0;
  Map<String, int> get categoryStats => data?.categoryStats ?? {};
  double get filterEfficiency => data?.filterEfficiency ?? 0.0;

  @override
  Future<void> fetchDataInternal() async {
    if (data?.isInitialized == true) return;
    try {
      final box = await StorageService.analysisResultBox;
      final history = box.values.toList().cast<ContentAnalysisResult>()
        ..sort((a, b) => b.analyzedAt.compareTo(a.analyzedAt));
      if (history.length > 100) history.removeRange(100, history.length);
      final categoryStats = <String, int>{};
      for (final result in history) {
        final contentType =
            ContentAnalysisHelper.getContentTypeName(result.contentType);
        categoryStats[contentType] = (categoryStats[contentType] ?? 0) + 1;
      }
      updateData(data!.copyWith(
        analysisHistory: history,
        isInitialized: true,
        totalAnalyzed: history.length,
        totalBlocked: history
            .where((r) => r.recommendedAction == FilterAction.block)
            .length,
        totalWarned: history
            .where((r) => r.recommendedAction == FilterAction.warning)
            .length,
        categoryStats: categoryStats,
      ));
      clearError();
    } catch (e) {
      setError('内容分析系统初始化失败: $e');
    }
  }

  Future<void> initialize() async {
    if (data?.isInitialized == true) return;
    try {
      await fetchDataInternal();
      clearError();
    } catch (e) {
      setError('内容分析系统初始化失败: $e');
    }
  }

  Future<ContentAnalysisResult?> analyzeContent({
    required String content,
    required ContentType contentType,
    String? contentId,
    ValuesProvider? valuesProvider,
    AIProvider? aiProvider,
    Map<String, dynamic>? customAIParams,
  }) async {
    updateData(data!.copyWith(isAnalyzing: true));

    try {
      final localScore = valuesProvider?.calculateMatchScore(content) ?? 0.5;
      double aiScore = localScore;
      Map<String, double> valueScores = {};
      var sentiment = const SentimentAnalysis(
          positive: 0.5,
          negative: 0.3,
          neutral: 0.2,
          dominantSentiment: 'neutral');

      if (aiProvider != null && aiProvider.hasAvailableServices) {
        try {
          final userValues = valuesProvider?.enabledTemplates
                  .map((t) => '${t.name}: ${t.description}')
                  .join('\n') ??
              '';
          final prompt = prompts.contentAnalysisPrompt
              .replaceAll('{{content}}', content)
              .replaceAll('{{userValues}}', userValues);

          final response = await aiProvider.executeRequest(
            prompt: prompt,
            providerId: customAIParams?['providerId'],
            modelId: customAIParams?['modelId'],
            parameters: customAIParams,
          );

          final responseContent = response?.content;
          if (responseContent != null) {
            final aiResult =
                ContentAnalysisHelper.parseAIResponse(responseContent);
            if (aiResult != null) {
              aiScore = (aiResult['overallScore'] ?? localScore).toDouble();
              final rawValueScores =
                  aiResult['valueScores'] as Map<String, dynamic>?;
              if (rawValueScores != null) {
                valueScores = rawValueScores
                    .map((k, v) => MapEntry(k, (v as num).toDouble()));
              }
              final rawSentiment =
                  aiResult['sentiment'] as Map<String, dynamic>?;
              if (rawSentiment != null) {
                sentiment = SentimentAnalysis(
                  positive: (rawSentiment['positive'] ?? 0.5).toDouble(),
                  negative: (rawSentiment['negative'] ?? 0.3).toDouble(),
                  neutral: (rawSentiment['neutral'] ?? 0.2).toDouble(),
                  dominantSentiment:
                      rawSentiment['dominantSentiment'] ?? 'neutral',
                );
              }
            }
          }
        } catch (e) {
          log('AI分析失败，使用本地分析结果: $e');
        }
      }

      final action = ContentAnalysisHelper.determineAction(aiScore);
      final result = ContentAnalysisResult(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        contentId: contentId ?? '',
        content: content,
        contentType: contentType,
        valueScores: valueScores,
        overallScore: aiScore,
        sentiment: sentiment,
        extractedTopics: ContentAnalysisHelper.extractTopics(content),
        matchedKeywords:
            ContentAnalysisHelper.extractKeywords(content, valuesProvider),
        recommendedAction: action,
        analyzedAt: DateTime.now(),
        aiProviderId: aiProvider?.healthyProviders.isNotEmpty == true
            ? aiProvider!.healthyProviders.first.id
            : '',
        promptTemplateId: 'content_analysis',
        rawResponse: {},
      );

      final box = await StorageService.analysisResultBox;
      await box.put(result.id, result);
      updateData((data ?? const ContentState()).copyWith(
        analysisHistory: [...(data?.analysisHistory ?? []), result],
        totalAnalyzed: (data?.totalAnalyzed ?? 0) + 1,
        totalBlocked:
            (data?.totalBlocked ?? 0) + (action == FilterAction.block ? 1 : 0),
        totalWarned:
            (data?.totalWarned ?? 0) + (action == FilterAction.warning ? 1 : 0),
        categoryStats: data?.categoryStats ?? {},
      ));
      clearError();
      return result;
    } catch (e) {
      setError('内容分析失败: $e');
      return null;
    } finally {
      updateData(data!.copyWith(isAnalyzing: false));
    }
  }

  Future<void> recordUserFeedback({
    required String contentId,
    required BehaviorType action,
    String? content,
    ContentType? contentType,
  }) async {
    try {
      final log = BehaviorLogModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'current_user', // TODO: Get current user ID from proper source
        actionType: action,
        contentType: contentType ?? ContentType.article,
        content: content ?? '',
        contentId: contentId,
        timestamp: DateTime.now(),
        metadata: {
          'source': 'user_feedback',
          'userFeedback': true,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
      final behaviorBox = await StorageService.behaviorLogBox;
      await behaviorBox.put(log.id, log);
      updateData((data ?? const ContentState())
          .copyWith(recentBehaviors: [...(data?.recentBehaviors ?? []), log]));
      clearError();
    } catch (e) {
      setError('记录用户反馈失败: $e');
    }
  }

  Map<String, dynamic> getFilterStatistics({int days = 30}) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final recentResults = (data?.analysisHistory ?? [])
        .where((result) => result.analyzedAt.isAfter(cutoffDate))
        .toList();
    final actionCounts = <FilterAction, int>{};
    final dailyStats = <String, int>{};
    for (final result in recentResults) {
      actionCounts[result.recommendedAction] =
          (actionCounts[result.recommendedAction] ?? 0) + 1;
      final dateKey =
          '${result.analyzedAt.year}-${result.analyzedAt.month.toString().padLeft(2, '0')}-${result.analyzedAt.day.toString().padLeft(2, '0')}';
      dailyStats[dateKey] = (dailyStats[dateKey] ?? 0) + 1;
    }
    final totalAnalyzed = recentResults.length;
    final avgScore = recentResults.isNotEmpty
        ? recentResults.map((r) => r.overallScore).reduce((a, b) => a + b) /
            recentResults.length
        : 0.0;
    return {
      'totalAnalyzed': totalAnalyzed,
      'actionCounts': actionCounts.map((k, v) => MapEntry(k.toString(), v)),
      'dailyStats': dailyStats,
      'averageScore': avgScore,
      'dateRange': {
        'start': cutoffDate.toIso8601String(),
        'end': DateTime.now().toIso8601String(),
      },
    };
  }

  Future<void> clearHistory() async {
    try {
      final box = await StorageService.analysisResultBox;
      final behaviorBox = await StorageService.behaviorLogBox;
      await box.clear();
      await behaviorBox.clear();
      updateData((data ?? const ContentState()).copyWith(
        analysisHistory: [],
        recentBehaviors: [],
        totalAnalyzed: 0,
        totalBlocked: 0,
        totalWarned: 0,
        categoryStats: {},
      ));
      clearError();
    } catch (e) {
      setError('清理历史数据失败: $e');
    }
  }
}
