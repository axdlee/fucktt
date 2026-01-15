// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import '../models/behavior_types.dart';

/// 举报原因
enum ReportReason {
  inappropriate, // 内容不当
  spam, // 垃圾信息
  harassment, // 骚扰
  fakeNews, // 虚假信息
  copyright, // 版权侵犯
  violence, // 暴力内容
  other, // 其他
}

extension ReportReasonExtension on ReportReason {
  String get description {
    switch (this) {
      case ReportReason.inappropriate:
        return '内容不当';
      case ReportReason.spam:
        return '垃圾信息';
      case ReportReason.harassment:
        return '骚扰信息';
      case ReportReason.fakeNews:
        return '虚假信息';
      case ReportReason.copyright:
        return '版权侵犯';
      case ReportReason.violence:
        return '暴力内容';
      case ReportReason.other:
        return '其他原因';
    }
  }
}

/// 屏蔽类型
enum BlockType {
  temporary, // 临时屏蔽
  permanent, // 永久屏蔽
  author, // 屏蔽作者
  topic, // 屏蔽话题
}

extension BlockTypeExtension on BlockType {
  String get description {
    switch (this) {
      case BlockType.temporary:
        return '临时屏蔽';
      case BlockType.permanent:
        return '永久屏蔽';
      case BlockType.author:
        return '屏蔽作者';
      case BlockType.topic:
        return '屏蔽话题';
    }
  }
}

/// 标记类型
enum MarkType {
  like, // 喜欢
  dislike, // 不喜欢
  bookmark, // 书签
  share, // 分享
}

extension MarkTypeExtension on MarkType {
  String get description {
    switch (this) {
      case MarkType.like:
        return '喜欢';
      case MarkType.dislike:
        return '不喜欢';
      case MarkType.bookmark:
        return '收藏';
      case MarkType.share:
        return '分享';
    }
  }

  BehaviorType get behaviorType {
    switch (this) {
      case MarkType.like:
        return BehaviorType.like;
      case MarkType.dislike:
        return BehaviorType.dislike;
      case MarkType.bookmark:
        return BehaviorType.bookmark;
      case MarkType.share:
        return BehaviorType.share;
    }
  }
}
