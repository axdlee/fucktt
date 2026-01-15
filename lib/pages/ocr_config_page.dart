// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../services/ocr_service_manager.dart';
import '../services/ocr/ocr_strategy.dart';
import '../services/ocr/ocr_service_status.dart';
import '../constants/app_constants.dart';
import '../widgets/molecular/ocr_status_overview_card.dart';
import '../widgets/molecular/ocr_china_recommendation_card.dart';
import '../widgets/molecular/ocr_strategy_selection_card.dart';
import '../widgets/molecular/ocr_service_providers_card.dart';
import '../widgets/molecular/ocr_test_results_card.dart';

/// 📱 OCR服务配置页面
/// 显示当前OCR服务状态，允许用户切换服务
class OCRConfigPage extends StatefulWidget {
  const OCRConfigPage({super.key});

  @override
  State<OCRConfigPage> createState() => _OCRConfigPageState();
}

class _OCRConfigPageState extends State<OCRConfigPage> {
  final OCRServiceManager _ocrManager = OCRServiceManager.instance;
  OCRServiceStatus? _status;
  Map<String, bool>? _serviceTests;
  bool _isLoading = true;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    _initializeAndCheckServices();
  }

  Future<void> _initializeAndCheckServices() async {
    setState(() => _isLoading = true);

    try {
      // 初始化OCR服务管理器
      await _ocrManager.initialize();

      // 获取状态
      _status = _ocrManager.getStatus();

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('OCR服务初始化失败: $e');
    }
  }

  Future<void> _testAllServices() async {
    setState(() => _isTesting = true);

    try {
      _serviceTests = await _ocrManager.testAllServices();
      setState(() {});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ 所有OCR服务测试完成'),
            backgroundColor: AppConstants.successColor,
          ),
        );
      }
    } catch (e) {
      _showError('服务测试失败: $e');
    } finally {
      setState(() => _isTesting = false);
    }
  }

  void _handleStrategyChanged(OCRStrategy strategy) {
    _ocrManager.setStrategy(strategy);
    setState(() {
      _status = _ocrManager.getStatus();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ 已切换到: ${strategy.displayName}'),
        backgroundColor: AppConstants.successColor,
      ),
    );
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OCR服务配置'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            onPressed: _isTesting ? null : _testAllServices,
            icon: _isTesting
                ? SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.speed),
            tooltip: '测试所有服务',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 当前状态概览
                  if (_status != null) OCRStatusOverviewCard(status: _status!),
                  SizedBox(height: 24.h),

                  // 国内使用建议
                  const OCRChinaRecommendationCard(),
                  SizedBox(height: 24.h),

                  // OCR策略选择
                  OCRStrategySelectionCard(
                    status: _status,
                    onStrategyChanged: _handleStrategyChanged,
                  ),
                  SizedBox(height: 24.h),

                  // 服务商状态
                  OCRServiceProvidersCard(status: _status),
                  SizedBox(height: 24.h),

                  // 服务测试结果
                  if (_serviceTests != null)
                    OCRTestResultsCard(serviceTests: _serviceTests!),
                ],
              ),
            ),
    );
  }
}
