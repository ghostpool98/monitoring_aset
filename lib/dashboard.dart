import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/asset.dart';
import 'form_asset.dart';
import 'login_page.dart';
import 'session.dart';
import 'helpers/pajak_helper.dart'; // berisi hitungStatusPajak
import 'utils/pajak_utils.dart';    // enum + warna + label



Widget badgeStatusPajak(StatusPajak status) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: warnaStatusPajak(status).withOpacity(0.15),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: warnaStatusPajak(status),
      ),
    ),
    child: Text(
      labelStatusPajak(status),
      style: TextStyle(
        color: warnaStatusPajak(status),
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}


class Dashboard extends StatelessWidget {
  final bool isPengurusBarang;

  const Dashboard({
    super.key,
    required this.isPengurusBarang,
  });


  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Asset>('assets');

    return Scaffold(
      appBar: AppBar(
  title: const Text("Monitoring Asset"),
  actions: [
    IconButton(
      icon: const Icon(Icons.logout),
      onPressed: () {
        // reset session
        Session.isPengurusBarang = false;

        // kembali ke login & hapus history
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      },
    ),
  ],
),


      floatingActionButton: isPengurusBarang
    ? FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormAsset()),
          );
        },
        child: const Icon(Icons.add),
      )
    : null,

      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, _, __) {
          if (box.isEmpty) {
            return const Center(
              child: Text("Belum ada data aset"),
            );
          }

          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final asset = box.getAt(index)!;
              StatusPajak? statusTahunan;
              StatusPajak? statusLimaTahunan;

              if (asset.kategori == "Kendaraan") {
                if (asset.pajakTahunanTerakhir != null) {
                  statusTahunan = hitungStatusPajak(
                    asset.pajakTahunanTerakhir!,
                    const Duration(days: 365),
                  );
                }

                if (asset.pajakLimaTahunanTerakhir != null) {
                  statusLimaTahunan = hitungStatusPajak(
                    asset.pajakLimaTahunanTerakhir!,
                    const Duration(days: 1825),
                  );
                }
              }
              return Card(
                child: ListTile(
                onTap: isPengurusBarang
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FormAsset(editAsset: asset),
                          ),
                        );
                      }
                    : null,
                title: Text(asset.nama),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${asset.kategori} - ${asset.pemegang}"),

                    if (asset.kategori == "Kendaraan" && statusTahunan != null)
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: warnaStatusPajak(statusTahunan).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "Pajak Tahunan: ${labelStatusPajak(statusTahunan)}",
                          style: TextStyle(
                            color: warnaStatusPajak(statusTahunan),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                trailing: asset.kategori == "Kendaraan"
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (statusTahunan != null)
                        badgeStatusPajak(statusTahunan!),
                      if (statusLimaTahunan != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: badgeStatusPajak(statusLimaTahunan!),
                        ),
                    ],
                  )
                : null,
              ),

              );
            },
          );
        },
      ),
    );
  }
}
