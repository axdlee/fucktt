// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'dart:developer';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../providers/app_provider.dart';
import '../providers/ai_provider.dart';
import '../providers/values_provider.dart';
import '../providers/content_provider.dart';
import '../constants/app_constants.dart';
import '../widgets/organism/home/home_status_card.dart';
import '../widgets/organism/home/home_quick_actions.dart';
import '../widgets/organism/home/home_statistics.dart';
import '../widgets/organism/home/home_recent_activities.dart';
import '../widgets/organism/home/home_ai_services.dart';

/// 应用主页
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProviders();
    });
  }

  Future<void> _initializeProviders() async {
    try {
      final appProvider = context.read<AppProvider>();
      final aiProvider = context.read<AIProvider>();
      final valuesProvider = context.read<ValuesProvider>();
      final contentProvider = context.read<ContentProvider>();

      if (!appProvider.isInitialized) {
        await appProvider.initialize();
      }

      if (!aiProvider.isInitialized) {
        await aiProvider.initialize();
      }

      if (!valuesProvider.isInitialized) {
        await valuesProvider.initialize();
      }

      if (!contentProvider.isInitialized) {
        await contentProvider.initialize();
      }
    } catch (e) {
      log('Provider初始化失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: Text(
          AppConstants.appName,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimaryColor,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: Consumer4<AppProvider, AIProvider, ValuesProvider, ContentProvider>(
        builder: (context, appProvider, aiProvider, valuesProvider,
            contentProvider, child) {
          if (appProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HomeStatusCard(),
                  SizedBox(height: 16.h),
                  const HomeQuickActions(),
                  SizedBox(height: 16.h),
                  const HomeStatistics(),
                  SizedBox(height: 16.h),
                  const HomeRecentActivities(),
                  SizedBox(height: 16.h),
                  const HomeAIServices(),
                  SizedBox(height: 80.h),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          final appSettings = appProvider.appSettings;
          if (!appSettings.enableFloatingButton) {
            return const SizedBox.shrink();
          }

          return FloatingActionButton(
            onPressed: () => _showQuickFilterDialog(),
            backgroundColor: AppConstants.primaryColor,
            child: const Icon(Icons.filter_alt_outlined, color: Colors.white),
          );
        },
      ),
    );
  }

  Future<void> _refreshData() async {
    final aiProvider = context.read<AIProvider>();
    final contentProvider = context.read<ContentProvider>();

    await Future.wait([
      aiProvider.refreshServices(),
      contentProvider.initialize(),
    ]);
  }

  void _showQuickFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('快速过滤'),
        content: const Text('此功能将在后续版本中实现'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}
