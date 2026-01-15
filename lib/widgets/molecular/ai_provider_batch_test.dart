// ignore_for_file: unawaited_futures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../providers/ai_provider.dart';

/// AI服务批量测试辅助类
class AIProviderBatchTest {
  static Future<void> testAll(
    BuildContext context,
    AIProvider aiProvider,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('测试所有服务'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 16.h),
            const Text('正在测试所有AI服务连接...'),
          ],
        ),
      ),
    );

    await aiProvider.refreshServices();

    if (context.mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('所有服务测试完成')),
      );
    }
  }
}
