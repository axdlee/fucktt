// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../models/behavior_log_model.dart';
import '../models/content_analysis_model.dart';

/// 内容分析状态模型
///
/// 封装ContentProvider的所有状态数据
class ContentState {
  final List<ContentAnalysisResult> analysisHistory;
  final List<BehaviorLogModel> recentBehaviors;
  final bool isAnalyzing;
  final bool isInitialized;

  // 过滤统计
  final int totalAnalyzed;
  final int totalBlocked;
  final int totalWarned;
  final Map<String, int> categoryStats;

  const ContentState({
    this.analysisHistory = const [],
    this.recentBehaviors = const [],
    this.isAnalyzing = false,
    this.isInitialized = false,
    this.totalAnalyzed = 0,
    this.totalBlocked = 0,
    this.totalWarned = 0,
    this.categoryStats = const {},
  });

  /// 过滤效率
  double get filterEfficiency =>
      totalAnalyzed > 0 ? (totalBlocked + totalWarned) / totalAnalyzed : 0.0;

  /// 复制并更新部分状态
  ContentState copyWith({
    List<ContentAnalysisResult>? analysisHistory,
    List<BehaviorLogModel>? recentBehaviors,
    bool? isAnalyzing,
    bool? isInitialized,
    int? totalAnalyzed,
    int? totalBlocked,
    int? totalWarned,
    Map<String, int>? categoryStats,
  }) {
    return ContentState(
      analysisHistory: analysisHistory ?? this.analysisHistory,
      recentBehaviors: recentBehaviors ?? this.recentBehaviors,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      isInitialized: isInitialized ?? this.isInitialized,
      totalAnalyzed: totalAnalyzed ?? this.totalAnalyzed,
      totalBlocked: totalBlocked ?? this.totalBlocked,
      totalWarned: totalWarned ?? this.totalWarned,
      categoryStats: categoryStats ?? this.categoryStats,
    );
  }

  @override
  String toString() {
    return 'ContentState('
        'analysisHistory: ${analysisHistory.length}, '
        'recentBehaviors: ${recentBehaviors.length}, '
        'isAnalyzing: $isAnalyzing, '
        'isInitialized: $isInitialized, '
        'totalAnalyzed: $totalAnalyzed)';
  }
}
