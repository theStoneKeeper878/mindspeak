// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class JournalEntryAdapter extends TypeAdapter<JournalEntry> {
  @override
  final int typeId = 0;

  @override
  JournalEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return JournalEntry(
      id: fields[0] as String,
      createdAt: fields[1] as DateTime,
      transcript: fields[2] as String,
      primaryEmotion: fields[3] as String,
      emotionIntensity: fields[4] as int,
      secondaryEmotions: (fields[5] as List).cast<String>(),
      valence: fields[6] as double,
      insight: fields[7] as String,
      wellnessSuggestion: fields[8] as String,
      keywords: (fields[9] as List).cast<String>(),
      durationSeconds: fields[10] as int,
    );
  }

  @override
  void write(BinaryWriter writer, JournalEntry obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.createdAt)
      ..writeByte(2)
      ..write(obj.transcript)
      ..writeByte(3)
      ..write(obj.primaryEmotion)
      ..writeByte(4)
      ..write(obj.emotionIntensity)
      ..writeByte(5)
      ..write(obj.secondaryEmotions)
      ..writeByte(6)
      ..write(obj.valence)
      ..writeByte(7)
      ..write(obj.insight)
      ..writeByte(8)
      ..write(obj.wellnessSuggestion)
      ..writeByte(9)
      ..write(obj.keywords)
      ..writeByte(10)
      ..write(obj.durationSeconds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JournalEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
