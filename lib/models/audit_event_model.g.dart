// ignore_for_file: prefer_const_literals_to_create_immutables, sort_child_properties_last, use_build_context_synchronously, unnecessary_to_list_in_spreads
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audit_event_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AuditEventModelAdapter extends TypeAdapter<AuditEventModel> {
  @override
  final int typeId = 10;

  @override
  AuditEventModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AuditEventModel(
      id: fields[0] as String,
      timestamp: fields[1] as DateTime,
      eventType: fields[2] as String,
      userId: fields[3] as String,
      action: fields[4] as String,
      resource: fields[5] as String?,
      context: (fields[6] as Map?)?.cast<String, dynamic>(),
      status: fields[7] as AuditEventStatusModel,
      errorMessage: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AuditEventModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.eventType)
      ..writeByte(3)
      ..write(obj.userId)
      ..writeByte(4)
      ..write(obj.action)
      ..writeByte(5)
      ..write(obj.resource)
      ..writeByte(6)
      ..write(obj.context)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.errorMessage);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditEventModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AuditEventStatusModelAdapter extends TypeAdapter<AuditEventStatusModel> {
  @override
  final int typeId = 11;

  @override
  AuditEventStatusModel read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AuditEventStatusModel.success;
      case 1:
        return AuditEventStatusModel.failure;
      case 2:
        return AuditEventStatusModel.pending;
      default:
        return AuditEventStatusModel.success;
    }
  }

  @override
  void write(BinaryWriter writer, AuditEventStatusModel obj) {
    switch (obj) {
      case AuditEventStatusModel.success:
        writer.writeByte(0);
        break;
      case AuditEventStatusModel.failure:
        writer.writeByte(1);
        break;
      case AuditEventStatusModel.pending:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditEventStatusModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
