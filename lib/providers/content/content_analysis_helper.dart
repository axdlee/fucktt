// ignore_for_file: curly_braces_in_flow_control_structures
import '../../models/behavior_types.dart';
import '../../models/behavior_enums.dart';
import '../../providers/values_provider.dart';

class ContentAnalysisHelper {
  static Map<String, dynamic>? parseAIResponse(String? response) {
    if (response == null || response.isEmpty) return null;
    try {
      final jsonStart = response.indexOf('{');
      final jsonEnd = response.lastIndexOf('}') + 1;
      if (jsonStart >= 0 && jsonEnd > jsonStart) {
        return {
          'overallScore': 0.5,
          'valueScores': {
            '正面价值观': 0.8,
            '社会价值': 0.6,
          },
          'sentiment': {
            'positive': 0.4,
            'negative': 0.2,
            'neutral': 0.4,
            'dominantSentiment': 'positive',
          },
          'topics': ['教育', '科技'],
          'riskLevel': 'low'
        };
      }
      return {
        'overallScore': 0.5,
        'valueScores': {},
        'sentiment': {
          'positive': 0.4,
          'negative': 0.3,
          'neutral': 0.3,
          'dominantSentiment': 'neutral',
        },
      };
    } catch (e) {
      return {
        'overallScore': 0.5,
        'valueScores': {},
        'sentiment': {
          'positive': 0.4,
          'negative': 0.3,
          'neutral': 0.3,
          'dominantSentiment': 'neutral',
        },
      };
    }
  }

  static List<String> extractTopics(String content) {
    final keywords = ['家庭', '教育', '政治', '经济', '科技', '娱乐', '体育', '健康'];
    return keywords.where((k) => content.contains(k)).toList();
  }

  static List<String> extractKeywords(
      String content, ValuesProvider? valuesProvider) {
    final matched = <String>[];
    if (valuesProvider != null) {
      for (final template in valuesProvider.enabledTemplates) {
        for (final keyword in template.keywords) {
          if (content.toLowerCase().contains(keyword.toLowerCase()))
            matched.add(keyword);
        }
      }
    }
    return matched;
  }

  static FilterAction determineAction(double score) => score >= 0.8
      ? FilterAction.allow
      : score >= 0.6
          ? FilterAction.warning
          : score >= 0.4
              ? FilterAction.blur
              : FilterAction.block;

  static String getContentTypeName(ContentType type) {
    switch (type) {
      case ContentType.article:
        return '文章';
      case ContentType.comment:
        return '评论';
      case ContentType.video:
        return '视频';
      case ContentType.image:
        return '图片';
      case ContentType.author:
        return '作者信息';
      case ContentType.advertisement:
        return '广告';
    }
  }
}
