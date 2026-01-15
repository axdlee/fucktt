// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

import 'behavior_types.dart';

part 'behavior_log_model.g.dart';

/// 用户行为日志模型
@HiveType(typeId: 9)
@JsonSerializable()
class BehaviorLogModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final BehaviorType actionType;

  @HiveField(3)
  final String? contentId; // 关联的内容ID

  @HiveField(4)
  final String content; // 内容文本

  @HiveField(5)
  final ContentType contentType;

  @HiveField(6)
  final String? authorId; // 作者ID

  @HiveField(7)
  final String? authorName; // 作者名称

  @HiveField(8)
  final DateTime timestamp;

  @HiveField(9)
  final Map<String, dynamic> metadata; // 额外元数据

  @HiveField(10)
  final double? confidence; // 置信度

  BehaviorLogModel({
    required this.id,
    required this.userId,
    required this.actionType,
    this.contentId,
    required this.content,
    required this.contentType,
    this.authorId,
    this.authorName,
    required this.timestamp,
    this.metadata = const {},
    this.confidence,
  });

  factory BehaviorLogModel.fromJson(Map<String, dynamic> json) =>
      _$BehaviorLogModelFromJson(json);

  Map<String, dynamic> toJson() => _$BehaviorLogModelToJson(this);

  BehaviorLogModel copyWith({
    String? id,
    String? userId,
    BehaviorType? actionType,
    String? contentId,
    String? content,
    ContentType? contentType,
    String? authorId,
    String? authorName,
    DateTime? timestamp,
    Map<String, dynamic>? metadata,
    double? confidence,
  }) {
    return BehaviorLogModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      actionType: actionType ?? this.actionType,
      contentId: contentId ?? this.contentId,
      content: content ?? this.content,
      contentType: contentType ?? this.contentType,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      timestamp: timestamp ?? this.timestamp,
      metadata: metadata ?? this.metadata,
      confidence: confidence ?? this.confidence,
    );
  }
}
