// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AssetAdapter extends TypeAdapter<Asset> {
  @override
  final int typeId = 0;

  @override
  Asset read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Asset(
      id: fields[0] as String,
      nama: fields[1] as String,
      kategori: fields[2] as String,
      pemegang: fields[3] as String,
      pajakTahunanTerakhir: fields[4] as DateTime?,
      pajakLimaTahunanTerakhir: fields[5] as DateTime?,
      nomorPolisi: fields[6] as String?,
      jenisKendaraan: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Asset obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.nama)
      ..writeByte(2)
      ..write(obj.kategori)
      ..writeByte(3)
      ..write(obj.pemegang)
      ..writeByte(4)
      ..write(obj.pajakTahunanTerakhir)
      ..writeByte(5)
      ..write(obj.pajakLimaTahunanTerakhir)
      ..writeByte(6)
      ..write(obj.nomorPolisi)
      ..writeByte(7)
      ..write(obj.jenisKendaraan);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssetAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
