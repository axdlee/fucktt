// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_config_enums.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FloatingButtonPositionAdapter
    extends TypeAdapter<FloatingButtonPosition> {
  @override
  final int typeId = 17;

  @override
  FloatingButtonPosition read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FloatingButtonPosition.topLeft;
      case 1:
        return FloatingButtonPosition.topRight;
      case 2:
        return FloatingButtonPosition.bottomLeft;
      case 3:
        return FloatingButtonPosition.bottomRight;
      case 4:
        return FloatingButtonPosition.centerLeft;
      case 5:
        return FloatingButtonPosition.centerRight;
      default:
        return FloatingButtonPosition.topLeft;
    }
  }

  @override
  void write(BinaryWriter writer, FloatingButtonPosition obj) {
    switch (obj) {
      case FloatingButtonPosition.topLeft:
        writer.writeByte(0);
        break;
      case FloatingButtonPosition.topRight:
        writer.writeByte(1);
        break;
      case FloatingButtonPosition.bottomLeft:
        writer.writeByte(2);
        break;
      case FloatingButtonPosition.bottomRight:
        writer.writeByte(3);
        break;
      case FloatingButtonPosition.centerLeft:
        writer.writeByte(4);
        break;
      case FloatingButtonPosition.centerRight:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FloatingButtonPositionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FilterLevelAdapter extends TypeAdapter<FilterLevel> {
  @override
  final int typeId = 20;

  @override
  FilterLevel read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FilterLevel.strict;
      case 1:
        return FilterLevel.balanced;
      case 2:
        return FilterLevel.relaxed;
      case 3:
        return FilterLevel.custom;
      default:
        return FilterLevel.strict;
    }
  }

  @override
  void write(BinaryWriter writer, FilterLevel obj) {
    switch (obj) {
      case FilterLevel.strict:
        writer.writeByte(0);
        break;
      case FilterLevel.balanced:
        writer.writeByte(1);
        break;
      case FilterLevel.relaxed:
        writer.writeByte(2);
        break;
      case FilterLevel.custom:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FilterLevelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
