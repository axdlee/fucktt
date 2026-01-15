// ignore_for_file: prefer_const_constructors, prefer_const_declarations, prefer_final_locals, prefer_final_fields, unawaited_futures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../providers/ai_provider.dart';
import '../models/ai_provider_model.dart';
import '../constants/app_constants.dart';
import '../widgets/organism/ai_provider_card.dart';
import '../widgets/organism/add_ai_provider_dialog.dart';
import '../widgets/molecular/status_overview.dart';
import '../widgets/molecular/overall_stats.dart';
import '../widgets/molecular/service_details.dart';
import '../widgets/molecular/performance_monitor.dart';
import '../widgets/molecular/load_balance_config_dialog.dart';
import '../widgets/molecular/empty_ai_providers_state.dart';
import '../widgets/molecular/ai_providers_filter.dart';
import '../widgets/molecular/ai_config_help_dialog.dart';
import '../widgets/molecular/ai_provider_test_dialog.dart';
import '../widgets/molecular/ai_provider_delete_dialog.dart';
import '../widgets/molecular/ai_provider_batch_test.dart';

/// AI服务配置页面
class AIConfigPage extends StatefulWidget {
  const AIConfigPage({super.key});

  @override
  State<AIConfigPage> createState() => _AIConfigPageState();
}

class _AIConfigPageState extends State<AIConfigPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _showOnlyEnabled = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: _buildAppBar(),
      body: Consumer<AIProvider>(
        builder: (context, aiProvider, child) {
          if (aiProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildProvidersTab(aiProvider),
              _buildStatisticsTab(aiProvider),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'AI服务配置',
        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
      ),
      backgroundColor: Colors.white,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: _showAddProviderDialog,
          tooltip: '添加AI服务',
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _refreshServices,
          tooltip: '刷新状态',
        ),
        _buildAppBarMenu(),
      ],
      bottom: TabBar(
        controller: _tabController,
        labelColor: AppConstants.primaryColor,
        unselectedLabelColor: AppConstants.textSecondaryColor,
        indicatorColor: AppConstants.primaryColor,
        tabs: const [
          Tab(text: 'AI服务列表'),
          Tab(text: '服务统计'),
        ],
      ),
    );
  }

  Widget _buildAppBarMenu() {
    return PopupMenuButton<String>(
      onSelected: _handleMenuAction,
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'help',
          child: Row(
            children: [
              Icon(Icons.help_outline),
              SizedBox(width: 8),
              Text('使用帮助'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'test_all',
          child: Row(
            children: [
              Icon(Icons.speed),
              SizedBox(width: 8),
              Text('测试所有服务'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProvidersTab(AIProvider aiProvider) {
    return Column(
      children: [
        AIProvidersFilter(
          showOnlyEnabled: _showOnlyEnabled,
          onFilterChanged: (value) => setState(() => _showOnlyEnabled = value),
        ),
        StatusOverview(
          totalProviders: aiProvider.providers.length,
          enabledProviders: aiProvider.enabledProviders.length,
          healthyProviders: aiProvider.healthyProviders.length,
        ),
        Expanded(child: _buildProvidersList(aiProvider)),
      ],
    );
  }

  Widget _buildStatisticsTab(AIProvider aiProvider) {
    final statistics = aiProvider.getServiceStatistics();

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OverallStats(statistics: statistics),
          SizedBox(height: 16.h),
          ServiceDetails(
            services: statistics['services'] as Map<String, dynamic>? ?? {},
            onLoadBalanceConfig: () => LoadBalanceConfigDialog.show(context),
          ),
          SizedBox(height: 16.h),
          PerformanceMonitor(
            hasActiveRequest: aiProvider.hasActiveRequest,
            onRefresh: _refreshServices,
          ),
        ],
      ),
    );
  }

  Widget _buildProvidersList(AIProvider aiProvider) {
    var providers =
        _showOnlyEnabled ? aiProvider.enabledProviders : aiProvider.providers;

    if (providers.isEmpty) {
      return EmptyAIProvidersState(onAddProvider: _showAddProviderDialog);
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: providers.length,
      itemBuilder: (context, index) {
        final provider = providers[index];
        final isHealthy = aiProvider.healthStatus[provider.id] ?? false;

        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: AIProviderCard(
            provider: provider,
            isHealthy: isHealthy,
            isLoading: aiProvider.isLoading,
            onToggle: () => aiProvider.toggleProvider(provider.id),
            onEdit: () => _editProvider(provider),
            onDelete: () => AIProviderDeleteDialog.show(context, provider.id),
            onTest: () =>
                AIProviderTestDialog.show(context, aiProvider, provider),
            onPriorityChanged: (priority) =>
                aiProvider.setProviderPriority(provider.id, priority),
          ),
        );
      },
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'help':
        AIConfigHelpDialog.show(context);
        break;
      case 'test_all':
        AIProviderBatchTest.testAll(context, context.read<AIProvider>());
        break;
    }
  }

  void _showAddProviderDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddAIProviderDialog(),
    );
  }

  void _refreshServices() {
    context.read<AIProvider>().refreshServices();
  }

  void _editProvider(AIProviderModel provider) {
    showDialog(
      context: context,
      builder: (context) => AddAIProviderDialog(editProvider: provider),
    );
  }
}
