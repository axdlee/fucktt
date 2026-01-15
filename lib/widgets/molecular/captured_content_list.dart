// ignore_for_file: avoid_dynamic_calls
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/app_constants.dart';
import '../../models/behavior_types.dart';

/// 捕获内容列表组件
/// 显示已捕获的内容列表，支持清空操作
class CapturedContentList extends StatelessWidget {
  final List<dynamic> contents;
  final VoidCallback onClear;

  // 常量样式
  static const double _kItemExtent = 100.0; // 估算的平均高度

  const CapturedContentList({
    super.key,
    required this.contents,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '捕获内容',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
                TextButton.icon(
                  onPressed: onClear,
                  icon: const Icon(Icons.clear),
                  label: const Text('清空'),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            if (contents.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Text(
                    '暂无捕获内容',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppConstants.textTertiaryColor,
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: _kItemExtent * contents.length,
                child: ListView.builder(
                  itemCount: contents.length,
                  itemExtent: _kItemExtent,
                  itemBuilder: (context, index) {
                    final content = contents[index];
                    return _CapturedContentItem(content: content);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 捕获内容项
class _CapturedContentItem extends StatelessWidget {
  final dynamic content;

  const _CapturedContentItem({
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppConstants.backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppConstants.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ContentTypeBadge(type: content['type']),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  _formatTimestamp(content['timestamp']),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppConstants.textTertiaryColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            content['text'],
            style: TextStyle(
              fontSize: 14.sp,
              color: AppConstants.textPrimaryColor,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}:${timestamp.second.toString().padLeft(2, '0')}';
  }
}

/// 内容类型标签
class _ContentTypeBadge extends StatelessWidget {
  final ContentType type;

  const _ContentTypeBadge({
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getContentTypeConfig(type);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        config.label,
        style: TextStyle(
          fontSize: 10.sp,
          color: config.color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  _ContentTypeConfig _getContentTypeConfig(ContentType type) {
    String label = '未知';
    Color color = Colors.grey;

    switch (type) {
      case ContentType.article:
        label = '文章';
        color = AppConstants.primaryColor;
        break;
      case ContentType.comment:
        label = '评论';
        color = AppConstants.infoColor;
        break;
      case ContentType.author:
        label = '作者';
        color = AppConstants.warningColor;
        break;
      case ContentType.video:
        label = '视频';
        color = AppConstants.secondaryColor;
        break;
      case ContentType.image:
        label = '图片';
        color = AppConstants.accentColor;
        break;
      case ContentType.advertisement:
        label = '广告';
        color = AppConstants.errorColor;
        break;
    }

    return _ContentTypeConfig(label: label, color: color);
  }
}

class _ContentTypeConfig {
  final String label;
  final Color color;

  const _ContentTypeConfig({
    required this.label,
    required this.color,
  });
}
