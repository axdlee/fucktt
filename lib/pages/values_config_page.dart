// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../providers/values_provider.dart';
import '../services/values_config_service.dart';
import '../constants/app_constants.dart';
import '../widgets/organism/add_value_dialog.dart';
import '../widgets/molecular/analysis_report_widget.dart';
import '../widgets/molecular/import_export_section_widget.dart';
import '../widgets/molecular/config_management_widget.dart';
import '../widgets/molecular/search_and_filter_widget.dart';
import '../widgets/molecular/black_white_list_section_widget.dart';
import '../widgets/molecular/values_config_dialogs.dart';
import '../widgets/molecular/templates_library_content.dart';
import '../widgets/molecular/my_values_tab.dart';

/// 价值观配置页面
class ValuesConfigPage extends StatefulWidget {
  const ValuesConfigPage({super.key});

  @override
  State<ValuesConfigPage> createState() => _ValuesConfigPageState();
}

class _ValuesConfigPageState extends State<ValuesConfigPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = '全部';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: Text(
          '价值观配置',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showAddValueDialog(),
            tooltip: '添加价值观',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppConstants.primaryColor,
          unselectedLabelColor: AppConstants.textSecondaryColor,
          indicatorColor: AppConstants.primaryColor,
          tabs: const [
            Tab(text: '我的价值观'),
            Tab(text: '模板库'),
            Tab(text: '个人档案'),
          ],
        ),
      ),
      body: Consumer<ValuesProvider>(
        builder: (context, valuesProvider, child) {
          if (valuesProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildMyValuesTab(valuesProvider),
              _buildTemplatesTab(valuesProvider),
              _buildProfileTab(valuesProvider),
            ],
          );
        },
      ),
    );
  }

  /// 构建我的价值观标签页
  Widget _buildMyValuesTab(ValuesProvider valuesProvider) {
    return MyValuesTab(
      searchController: _searchController,
      onAddNew: _showAddValueDialog,
    );
  }

  /// 构建模板库标签页
  Widget _buildTemplatesTab(ValuesProvider valuesProvider) {
    final categories = valuesProvider.templatesByCategory;

    return Column(
      children: [
        SearchAndFilterWidget(
          searchController: _searchController,
          searchQuery: _searchQuery,
          selectedCategory: _selectedCategory,
          onSearchChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          onCategoryChanged: (category) {
            setState(() {
              _selectedCategory = category;
            });
          },
        ),
        Expanded(
          child: TemplatesLibraryContent(
            categories: categories,
          ),
        ),
      ],
    );
  }

  /// 构建个人档案标签页
  Widget _buildProfileTab(ValuesProvider valuesProvider) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 价值观分析报告
          _buildAnalysisReport(valuesProvider),

          SizedBox(height: 16.h),

          // 黑白名单管理
          _buildBlackWhiteListSection(valuesProvider),

          SizedBox(height: 16.h),

          // 配置管理
          ConfigManagementWidget(
            onResetToDefault: _resetToDefault,
            onShowHelp: _showHelp,
          ),

          SizedBox(height: 16.h),

          // 导入导出功能
          _buildImportExportSection(valuesProvider),
        ],
      ),
    );
  }

  /// 构建分析报告
  Widget _buildAnalysisReport(ValuesProvider valuesProvider) {
    final report = valuesProvider.getValueAnalysisReport();

    return AnalysisReportWidget(
      totalTemplates: report['totalTemplates'] ?? 0,
      enabledTemplates: report['enabledTemplates'] ?? 0,
      customTemplates: report['customTemplates'] ?? 0,
      categories: report['categories'] ?? 0,
      lastUpdated: report['lastUpdated'] != null
          ? ValuesConfigService.formatDateTime(report['lastUpdated'])
          : null,
    );
  }

  /// 构建黑白名单区域
  Widget _buildBlackWhiteListSection(ValuesProvider valuesProvider) {
    final blacklist = valuesProvider.userProfile?.blacklist ?? [];
    final whitelist = valuesProvider.userProfile?.whitelist ?? [];

    return BlackWhiteListSectionWidget(
      blacklist: blacklist,
      whitelist: whitelist,
      onBlacklistAdd: (keyword) => valuesProvider.addBlacklistKeyword(keyword),
      onBlacklistRemove: (keyword) =>
          valuesProvider.removeBlacklistKeyword(keyword),
      onWhitelistAdd: (keyword) => valuesProvider.addWhitelistKeyword(keyword),
      onWhitelistRemove: (keyword) =>
          valuesProvider.removeWhitelistKeyword(keyword),
    );
  }

  /// 构建导入导出区域
  Widget _buildImportExportSection(ValuesProvider valuesProvider) {
    return ImportExportSectionWidget(
      onExport: () => _exportValues(valuesProvider),
      onImport: () => _importValues(valuesProvider),
    );
  }

  /// 显示添加价值观对话框
  void _showAddValueDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddValueDialog(),
    );
  }

  /// 导出价值观配置
  Future<void> _exportValues(ValuesProvider valuesProvider) async {
    await ValuesConfigService.exportValues(context, valuesProvider);
  }

  /// 导入价值观配置
  Future<void> _importValues(ValuesProvider valuesProvider) async {
    await ValuesConfigService.importValues(context, valuesProvider);
  }

  /// 重置为默认
  Future<void> _resetToDefault() async {
    final valuesProvider = context.read<ValuesProvider>();
    await ValuesConfigService.resetToDefault(context, valuesProvider);
  }

  /// 显示帮助
  Future<void> _showHelp() async {
    await ValuesConfigDialogs.showHelpDialog(context);
  }
}
