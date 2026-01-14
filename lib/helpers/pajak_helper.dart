import '../utils/pajak_utils.dart';


StatusPajak hitungStatusPajak(
  DateTime tanggalTerakhir,
  Duration interval,
) {
  final tanggalJatuhTempo = tanggalTerakhir.add(interval);
  final sekarang = DateTime.now();

  final selisihHari =
      tanggalJatuhTempo.difference(sekarang).inDays;

  if (selisihHari < 0) {
    return StatusPajak.telat;
  } else if (selisihHari <= 7) {
    return StatusPajak.warning;
  } else {
    return StatusPajak.aman;
  }
}

