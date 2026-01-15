// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'behavior_log_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BehaviorLogModelAdapter extends TypeAdapter<BehaviorLogModel> {
  @override
  final int typeId = 9;

  @override
  BehaviorLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BehaviorLogModel(
      id: fields[0] as String,
      userId: fields[1] as String,
      actionType: fields[2] as BehaviorType,
      contentId: fields[3] as String?,
      content: fields[4] as String,
      contentType: fields[5] as ContentType,
      authorId: fields[6] as String?,
      authorName: fields[7] as String?,
      timestamp: fields[8] as DateTime,
      metadata: (fields[9] as Map).cast<String, dynamic>(),
      confidence: fields[10] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, BehaviorLogModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.actionType)
      ..writeByte(3)
      ..write(obj.contentId)
      ..writeByte(4)
      ..write(obj.content)
      ..writeByte(5)
      ..write(obj.contentType)
      ..writeByte(6)
      ..write(obj.authorId)
      ..writeByte(7)
      ..write(obj.authorName)
      ..writeByte(8)
      ..write(obj.timestamp)
      ..writeByte(9)
      ..write(obj.metadata)
      ..writeByte(10)
      ..write(obj.confidence);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BehaviorLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BehaviorLogModel _$BehaviorLogModelFromJson(Map<String, dynamic> json) =>
    BehaviorLogModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      actionType: $enumDecode(_$BehaviorTypeEnumMap, json['actionType']),
      contentId: json['contentId'] as String?,
      content: json['content'] as String,
      contentType: $enumDecode(_$ContentTypeEnumMap, json['contentType']),
      authorId: json['authorId'] as String?,
      authorName: json['authorName'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      metadata: json['metadata'] as Map<String, dynamic>? ?? const {},
      confidence: (json['confidence'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$BehaviorLogModelToJson(BehaviorLogModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'actionType': _$BehaviorTypeEnumMap[instance.actionType]!,
      'contentId': instance.contentId,
      'content': instance.content,
      'contentType': _$ContentTypeEnumMap[instance.contentType]!,
      'authorId': instance.authorId,
      'authorName': instance.authorName,
      'timestamp': instance.timestamp.toIso8601String(),
      'metadata': instance.metadata,
      'confidence': instance.confidence,
    };

const _$BehaviorTypeEnumMap = {
  BehaviorType.like: 'like',
  BehaviorType.dislike: 'dislike',
  BehaviorType.share: 'share',
  BehaviorType.comment: 'comment',
  BehaviorType.report: 'report',
  BehaviorType.block: 'block',
  BehaviorType.read: 'read',
  BehaviorType.skip: 'skip',
  BehaviorType.bookmark: 'bookmark',
  BehaviorType.follow: 'follow',
  BehaviorType.unfollow: 'unfollow',
};

const _$ContentTypeEnumMap = {
  ContentType.article: 'article',
  ContentType.comment: 'comment',
  ContentType.video: 'video',
  ContentType.image: 'image',
  ContentType.author: 'author',
  ContentType.advertisement: 'advertisement',
};
