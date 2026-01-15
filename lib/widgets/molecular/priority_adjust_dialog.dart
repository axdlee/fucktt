// ignore_for_file: prefer_final_locals, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../models/ai_provider_model.dart';

/// 优先级调整对话框
class PriorityAdjustDialog extends StatefulWidget {
  final AIProviderModel provider;
  final Function(int)? onPriorityChanged;

  const PriorityAdjustDialog({
    super.key,
    required this.provider,
    this.onPriorityChanged,
  });

  @override
  State<PriorityAdjustDialog> createState() => _PriorityAdjustDialogState();
}

class _PriorityAdjustDialogState extends State<PriorityAdjustDialog> {
  late int _currentPriority;

  @override
  void initState() {
    super.initState();
    // 确保优先级值在有效范围内（1-10）
    // 特殊处理：如果是模拟服务的99优先级，显示为10（最低优先级）
    _currentPriority = widget.provider.priority;
    if (_currentPriority > 10) {
      _currentPriority = 10; // 超出范围的值统一设为最低优先级
    } else if (_currentPriority < 1) {
      _currentPriority = 1; // 低于范围的值统一设为最高优先级
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('调整优先级'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('当前优先级：$_currentPriority'),
          SizedBox(height: 16.h),
          Slider(
            value: _currentPriority.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            label: _currentPriority.toString(),
            onChanged: (value) {
              setState(() {
                _currentPriority = value.toInt();
              });
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('低优先级', style: TextStyle(fontSize: 12.sp)),
              Text('高优先级', style: TextStyle(fontSize: 12.sp)),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            // 如果原始优先级是99（模拟服务），保持不变
            int finalPriority = widget.provider.priority > 10
                ? widget.provider.priority
                : _currentPriority;
            widget.onPriorityChanged?.call(finalPriority);
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}
