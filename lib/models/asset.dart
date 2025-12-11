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

  @HiveField(4)
  DateTime? pajakTahunan;

  Asset({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.pemegang,
    this.pajakTahunan,
  });
}
