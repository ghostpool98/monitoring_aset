import 'package:flutter/material.dart';
import 'models/asset.dart';
import 'utils/pajak_utils.dart';
import 'helpers/pajak_helper.dart';
import 'form_asset.dart';

class DetailAssetPage extends StatefulWidget {
  final Asset asset;
  final bool isPengurusBarang;

  const DetailAssetPage({
    super.key,
    required this.asset,
    required this.isPengurusBarang,
  });

  @override
  State<DetailAssetPage> createState() => _DetailAssetPageState();
}

class _DetailAssetPageState extends State<DetailAssetPage> {
  late Asset asset;

  @override
  void initState() {
    super.initState();
    asset = widget.asset;
  }

  @override
  Widget build(BuildContext context) {
    StatusPajak? statusTahunan;
    StatusPajak? statusLimaTahunan;

    if (asset.kategori == "Kendaraan") {
      if (asset.pajakTahunanTerakhir != null) {
        statusTahunan =
            hitungStatusPajak(asset.pajakTahunanTerakhir!);
      }
      if (asset.pajakLimaTahunanTerakhir != null) {
        statusLimaTahunan =
            hitungStatusPajak(asset.pajakLimaTahunanTerakhir!);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Aset"),
        actions: [
          if (widget.isPengurusBarang)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FormAsset(editAsset: asset),
                  ),
                );
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              asset.nama,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text("Kategori: ${asset.kategori}"),
            Text("Pemegang: ${asset.pemegang}"),

            if (asset.kategori == "Kendaraan") ...[
              const Divider(height: 32),

              if (asset.nomorPolisi != null)
                Text("Nomor Polisi: ${asset.nomorPolisi}"),

              const SizedBox(height: 12),

              if (statusTahunan != null)
                _pajakInfo(
                  title: "Pajak Tahunan",
                  tanggal: asset.pajakTahunanTerakhir!,
                  status: statusTahunan,
                  onBayar: widget.isPengurusBarang
                      ? () {
                          setState(() {
                            asset.pajakTahunanTerakhir =
                                DateTime(
                                  asset.pajakTahunanTerakhir!.year + 1,
                                  asset.pajakTahunanTerakhir!.month,
                                  asset.pajakTahunanTerakhir!.day,
                                );
                            asset.save();
                          });
                        }
                      : null,
                ),

              const SizedBox(height: 12),

              if (statusLimaTahunan != null)
                _pajakInfo(
                  title: "Pajak 5 Tahunan",
                  tanggal: asset.pajakLimaTahunanTerakhir!,
                  status: statusLimaTahunan,
                  onBayar: widget.isPengurusBarang
                      ? () {
                          setState(() {
                            asset.pajakLimaTahunanTerakhir =
                                DateTime(
                                  asset.pajakLimaTahunanTerakhir!.year + 5,
                                  asset.pajakLimaTahunanTerakhir!.month,
                                  asset.pajakLimaTahunanTerakhir!.day,
                                );
                            asset.save();
                          });
                        }
                      : null,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _pajakInfo({
    required String title,
    required DateTime tanggal,
    required StatusPajak status,
    VoidCallback? onBayar,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: warnaStatusPajak(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: warnaStatusPajak(status)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text("Tanggal terakhir: ${tanggal.toLocal()}"),
          const SizedBox(height: 4),
          Text(
            "Status: ${labelStatusPajak(status)}",
            style: TextStyle(
              color: warnaStatusPajak(status),
              fontWeight: FontWeight.bold,
            ),
          ),
          if (onBayar != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: onBayar,
                icon: const Icon(Icons.check),
                label: const Text("Sudah Bayar"),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
