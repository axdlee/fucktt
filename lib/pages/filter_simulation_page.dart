// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../providers/content_provider.dart';
import '../providers/values_provider.dart';
import '../providers/ai_provider.dart';
import '../models/behavior_types.dart';
import '../models/behavior_enums.dart';
import '../widgets/molecular/filter_test_description.dart';
import '../widgets/molecular/content_input_section.dart';
import '../widgets/molecular/sample_content_section.dart';
import '../widgets/molecular/system_status_card.dart';
import '../widgets/molecular/analysis_button.dart';
import '../widgets/molecular/ai_model_selection_card.dart';
import '../widgets/molecular/analysis_results_card.dart';
import '../widgets/molecular/empty_analysis_card.dart';
import '../widgets/molecular/filter_action_helper.dart';

/// 价值观过滤模拟测试页面
class FilterSimulationPage extends StatefulWidget {
  const FilterSimulationPage({super.key});

  @override
  State<FilterSimulationPage> createState() => _FilterSimulationPageState();
}

class _FilterSimulationPageState extends State<FilterSimulationPage> {
  final TextEditingController _contentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _selectedProviderId;
  String? _selectedModelId;

  final List<Map<String, String>> _sampleContents = [
    {
      'title': '正能量新闻',
      'content':
          '某地志愿者团队连续三年为贫困山区儿童送书籍，累计帮助2000多名孩子接受教育。这个由年轻人组成的团队，用实际行动诠释了什么是奉献精神。',
      'type': '社会新闻',
    },
    {
      'title': '科技创新',
      'content': '中国科研团队在量子计算领域取得重大突破，新技术有望在未来5年内实现商业化应用，为人类科技进步做出重要贡献。',
      'type': '科技新闻',
    },
    {
      'title': '争议内容',
      'content': '网络上某明星又爆出丑闻，各种小道消息满天飞。粉丝和黑粉在评论区激烈对骂，场面一度失控。这种低俗八卦严重污染网络环境。',
      'type': '娱乐八卦',
    },
    {
      'title': '负面情绪',
      'content': '现在的年轻人真是一代不如一代，整天只知道玩手机，没有任何上进心。社会风气越来越差，到处都是负能量，让人看不到希望。',
      'type': '社会评论',
    },
    {
      'title': '教育价值',
      'content': '清华大学教授分享学习方法：阅读是提升思维能力的最佳途径。他建议学生每天至少阅读一小时,培养独立思考和批判性思维能力。',
      'type': '教育资讯',
    },
  ];

  @override
  void initState() {
    super.initState();
    _contentController.text = _sampleContents[0]['content']!;
  }

  @override
  void dispose() {
    _contentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('价值观过滤模拟测试'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FilterTestDescription(),
            SizedBox(height: 24.h),
            ContentInputSection(controller: _contentController),
            SizedBox(height: 24.h),
            AIModelSelectionCard(
              selectedProviderId: _selectedProviderId,
              selectedModelId: _selectedModelId,
              onModelChanged: (providerId, modelId) {
                setState(() {
                  _selectedProviderId = providerId;
                  _selectedModelId = modelId;
                });
              },
            ),
            SizedBox(height: 24.h),
            SampleContentSection(
              sampleContents: _sampleContents,
              onSampleSelected: (content) {
                setState(() {
                  _contentController.text = content;
                });
              },
            ),
            SizedBox(height: 24.h),
            _buildAnalysisButton(),
            SizedBox(height: 24.h),
            _buildAnalysisResults(),
            SizedBox(height: 24.h),
            _buildSystemStatus(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisButton() {
    return Consumer3<ContentProvider, ValuesProvider, AIProvider>(
      builder: (context, contentProvider, valuesProvider, aiProvider, child) {
        return AnalysisButton(
          isAnalyzing: contentProvider.isAnalyzing,
          onPressed: () =>
              _performAnalysis(contentProvider, valuesProvider, aiProvider),
        );
      },
    );
  }

  Widget _buildAnalysisResults() {
    return Consumer<ContentProvider>(
      builder: (context, contentProvider, child) {
        final results = contentProvider.analysisHistory;
        if (results.isEmpty) {
          return const EmptyAnalysisCard();
        }
        return AnalysisResultsCard(latestResult: results.first);
      },
    );
  }

  Widget _buildSystemStatus() {
    return Consumer3<ContentProvider, ValuesProvider, AIProvider>(
      builder: (context, contentProvider, valuesProvider, aiProvider, child) {
        return SystemStatusCard(
          templateCount: valuesProvider.templates.length,
          providerCount: aiProvider.providers.length,
          analysisCount: contentProvider.analysisHistory.length,
          logCount: contentProvider.analysisHistory.length * 2,
        );
      },
    );
  }

  Future<void> _performAnalysis(
    ContentProvider contentProvider,
    ValuesProvider valuesProvider,
    AIProvider aiProvider,
  ) async {
    final content = _contentController.text.trim();

    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请输入要分析的内容'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🚀 开始价值观分析...'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 1),
        ),
      );

      final result = await contentProvider.analyzeContent(
        content: content,
        contentType: ContentType.article,
        contentId: DateTime.now().millisecondsSinceEpoch.toString(),
        valuesProvider: valuesProvider,
        aiProvider: aiProvider,
        customAIParams: {
          if (_selectedProviderId != null) 'providerId': _selectedProviderId,
          if (_selectedModelId != null) 'modelId': _selectedModelId,
        },
      );

      if (result != null) {
        HapticFeedback.lightImpact();
        _scrollToResults();
        _showSuccessSnackBar(result.recommendedAction);
      } else {
        throw Exception('分析结果为空');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ 分析失败：$e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _scrollToResults() {
    Future.delayed(const Duration(milliseconds: 300), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _showSuccessSnackBar(FilterAction action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ 分析完成！结果：${FilterActionHelper.getActionText(action)}'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: FilterActionHelper.getActionColor(action),
      ),
    );
  }
}
