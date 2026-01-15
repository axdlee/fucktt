// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'app_settings_model.dart';
import 'filter_settings_model.dart';
import 'privacy_settings_model.dart';

part 'user_config_model.g.dart';

@HiveType(typeId: 16)
@JsonSerializable()
class UserConfigModel {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final String userName;

  @HiveField(2)
  final String? avatar;

  @HiveField(3)
  final AppSettings appSettings;

  @HiveField(4)
  final FilterSettings filterSettings;

  @HiveField(5)
  final PrivacySettings privacySettings;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final DateTime updatedAt;

  @HiveField(8)
  final String version; // 配置版本号

  UserConfigModel({
    required this.userId,
    required this.userName,
    this.avatar,
    required this.appSettings,
    required this.filterSettings,
    required this.privacySettings,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
  });

  factory UserConfigModel.fromJson(Map<String, dynamic> json) =>
      _$UserConfigModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserConfigModelToJson(this);

  UserConfigModel copyWith({
    String? userId,
    String? userName,
    String? avatar,
    AppSettings? appSettings,
    FilterSettings? filterSettings,
    PrivacySettings? privacySettings,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? version,
  }) {
    return UserConfigModel(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      avatar: avatar ?? this.avatar,
      appSettings: appSettings ?? this.appSettings,
      filterSettings: filterSettings ?? this.filterSettings,
      privacySettings: privacySettings ?? this.privacySettings,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      version: version ?? this.version,
    );
  }
}
