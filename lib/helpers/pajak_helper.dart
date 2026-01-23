import '../utils/pajak_utils.dart';


StatusPajak hitungStatusPajak(DateTime tanggalJatuhTempo) {
  final sekarang = DateTime.now();

  // hitung selisih hari terhadap jatuh tempo
  final selisihHari =
      tanggalJatuhTempo.difference(sekarang).inDays;

  if (selisihHari < 0) {
    return StatusPajak.telat;     // H+1 ke atas
  } else if (selisihHari <= 7) {
    return StatusPajak.warning;   // H-7 s.d H-0
  } else {
    return StatusPajak.aman;      // > H-7
  }
}

DateTime tambahDeadlineTahunan(DateTime tanggal) {
  return DateTime(
    tanggal.year + 1,
    tanggal.month,
    tanggal.day,
  );
}

DateTime tambahDeadlineLimaTahunan(DateTime tanggal) {
  return DateTime(
    tanggal.year + 5,
    tanggal.month,
    tanggal.day,
  );
}


