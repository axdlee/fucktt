// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/app_constants.dart';
import '../widgets/molecular/filter_stats_card.dart';
import '../widgets/molecular/filter_history_list.dart';
import '../widgets/molecular/filter_history_helper.dart';

class FilterHistoryPage extends StatefulWidget {
  const FilterHistoryPage({super.key});

  @override
  State<FilterHistoryPage> createState() => _FilterHistoryPageState();
}

class _FilterHistoryPageState extends State<FilterHistoryPage> {
  final List<Map<String, dynamic>> _filterHistory = [
    {
      'id': '1',
      'content': '这是一篇关于科技创新的文章，讲述了人工智能在未来的发展前景和对社会的积极影响。',
      'valueScore': 0.85,
      'sentiment': '积极',
      'action': '允许',
      'topics': ['科技', '创新', '人工智能'],
      'matchedKeywords': ['积极', '创新', '发展'],
      'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
      'source': '今日头条',
    },
    {
      'id': '2',
      'content': '网络上一些不实信息和恶意言论正在传播，影响着社会的和谐稳定。',
      'valueScore': 0.25,
      'sentiment': '消极',
      'action': '拦截',
      'topics': ['虚假信息', '社会问题'],
      'matchedKeywords': ['不实', '恶意', '消极'],
      'timestamp': DateTime.now().subtract(const Duration(minutes: 15)),
      'source': '微博',
    },
    {
      'id': '3',
      'content': '家庭教育的重要性及其对孩子成长的深远影响，如何培养孩子的品格和价值观。',
      'valueScore': 0.75,
      'sentiment': '中性',
      'action': '警告',
      'topics': ['家庭教育', '品格培养'],
      'matchedKeywords': ['教育', '品格', '价值观'],
      'timestamp': DateTime.now().subtract(const Duration(hours: 1)),
      'source': '知乎',
    },
    {
      'id': '4',
      'content': '环保主题的文章，关注可持续发展和绿色生活方式，倡导低碳环保理念。',
      'valueScore': 0.92,
      'sentiment': '积极',
      'action': '允许',
      'topics': ['环保', '可持续发展'],
      'matchedKeywords': ['环保', '可持续', '绿色'],
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
      'source': '网易新闻',
    },
    {
      'id': '5',
      'content': '有关金融投资的风险警示文章，提醒投资者理性投资，警惕各种投资陷阱。',
      'valueScore': 0.68,
      'sentiment': '中性',
      'action': '模糊',
      'topics': ['金融投资', '风险管理'],
      'matchedKeywords': ['理性', '警惕', '风险'],
      'timestamp': DateTime.now().subtract(const Duration(hours: 3)),
      'source': '财经网',
    },
  ];

  String _selectedFilter = '全部';
  String _selectedSort = '时间降序';

  @override
  Widget build(BuildContext context) {
    final filteredHistory = FilterHistoryHelper.filterAndSort(
      _filterHistory,
      _selectedFilter,
      _selectedSort,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('过滤历史'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() {
                _selectedSort = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: '时间降序', child: Text('时间降序')),
              const PopupMenuItem(value: '时间升序', child: Text('时间升序')),
              const PopupMenuItem(value: '分数降序', child: Text('分数降序')),
              const PopupMenuItem(value: '分数升序', child: Text('分数升序')),
            ],
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: '全部', child: Text('全部')),
              const PopupMenuItem(value: '允许', child: Text('允许')),
              const PopupMenuItem(value: '警告', child: Text('警告')),
              const PopupMenuItem(value: '模糊', child: Text('模糊')),
              const PopupMenuItem(value: '拦截', child: Text('拦截')),
            ],
          ),
        ],
      ),
      backgroundColor: AppConstants.backgroundColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            // 统计信息
            FilterStatsCard(filterHistory: _filterHistory),

            SizedBox(height: 16.h),

            // 过滤历史列表
            FilterHistoryList(
              history: filteredHistory,
              selectedFilter: _selectedFilter,
              selectedSort: _selectedSort,
            ),
          ],
        ),
      ),
    );
  }
}
