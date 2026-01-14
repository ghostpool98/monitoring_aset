import 'package:hive/hive.dart';

part 'asset.g.dart';

@HiveType(typeId: 0)
class Asset extends HiveObject {
  
  @HiveField(0)
  String id;

  @HiveField(1)
  String nama;

  @HiveField(2)
  String kategori;

  @HiveField(3)
  String pemegang;

  // ===== KHUSUS KENDARAAN (OPSIONAL) =====
  @HiveField(4)
  DateTime? pajakTahunanTerakhir;

  @HiveField(5)
  DateTime? pajakLimaTahunanTerakhir;

  @HiveField(6)
  String? nomorPolisi;

  @HiveField(7)
  String? jenisKendaraan;

  Asset({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.pemegang,
    this.pajakTahunanTerakhir,
    this.pajakLimaTahunanTerakhir,
    this.nomorPolisi,
    this.jenisKendaraan,
  });
}
