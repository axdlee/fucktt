// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';

/// 行为类型枚举
@HiveType(typeId: 10)
enum BehaviorType {
  @HiveField(0)
  like, // 点赞

  @HiveField(1)
  dislike, // 点踩

  @HiveField(2)
  share, // 分享

  @HiveField(3)
  comment, // 评论

  @HiveField(4)
  report, // 举报

  @HiveField(5)
  block, // 屏蔽

  @HiveField(6)
  read, // 阅读

  @HiveField(7)
  skip, // 跳过

  @HiveField(8)
  bookmark, // 收藏

  @HiveField(9)
  follow, // 关注作者

  @HiveField(10)
  unfollow, // 取消关注
}

/// 内容类型枚举
@HiveType(typeId: 11)
enum ContentType {
  @HiveField(0)
  article, // 文章

  @HiveField(1)
  comment, // 评论

  @HiveField(2)
  video, // 视频

  @HiveField(3)
  image, // 图片

  @HiveField(4)
  author, // 作者信息

  @HiveField(5)
  advertisement, // 广告
}
