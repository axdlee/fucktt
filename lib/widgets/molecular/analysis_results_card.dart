// ignore_for_file: avoid_dynamic_calls
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../atomic/app_card.dart';
import 'filter_action_card.dart';
import 'score_display.dart';
import 'sentiment_analysis.dart' as sentiment_ui;
import 'analysis_details.dart';

/// 分析结果卡片组件
class AnalysisResultsCard extends StatelessWidget {
  final dynamic latestResult;

  const AnalysisResultsCard({
    super.key,
    required this.latestResult,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          SizedBox(height: 16.h),
          FilterActionCard(action: latestResult.recommendedAction),
          SizedBox(height: 12.h),
          ScoreDisplay(overallScore: latestResult.overallScore),
          SizedBox(height: 12.h),
          sentiment_ui.SentimentAnalysisDisplay(
            sentiment: {
              'positive': latestResult.sentiment.positive,
              'negative': latestResult.sentiment.negative,
              'neutral': latestResult.sentiment.neutral,
            },
          ),
          SizedBox(height: 12.h),
          AnalysisDetails(result: latestResult),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.analytics,
          color: Theme.of(context).colorScheme.primary,
        ),
        SizedBox(width: 8.w),
        Text(
          '📊 分析结果',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
