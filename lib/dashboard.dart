import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/asset.dart';
import 'form_asset.dart';
import 'login_page.dart';
import 'session.dart';
import 'helpers/pajak_helper.dart';
import 'utils/pajak_utils.dart';
import 'detail_asset_page.dart';

enum FilterPajak {
  semua,
  telat,
  warning,
}


// PRIORITAS SORTING
int prioritasStatus(StatusPajak status) {
  switch (status) {
    case StatusPajak.telat:
      return 0;
    case StatusPajak.warning:
      return 1;
    case StatusPajak.aman:
      return 2;
  }
}

// BADGE STATUS
Widget badgeStatusPajak(StatusPajak status) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: warnaStatusPajak(status).withOpacity(0.15),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: warnaStatusPajak(status)),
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

class Dashboard extends StatefulWidget {
  final bool isPengurusBarang;

  const Dashboard({super.key, required this.isPengurusBarang});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String keyword = '';
  FilterPajak filter = FilterPajak.semua;

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Asset>('assets');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, _, __) {
        final allAssets = box.values.toList();

        // =====================
        // SEARCH FILTER
        // =====================
        // =====================
        // SEARCH + FILTER
        // =====================
        final assets = allAssets.where((asset) {
          // SEARCH
          final cocokSearch =
              asset.nama.toLowerCase().contains(keyword.toLowerCase());

          if (!cocokSearch) return false;

          // FILTER PAJAK
          if (filter == FilterPajak.semua) return true;

          if (asset.kategori != "Kendaraan") return false;
          if (asset.pajakTahunanTerakhir == null) return false;

          final status =
              hitungStatusPajak(asset.pajakTahunanTerakhir!);

          if (filter == FilterPajak.telat &&
              status == StatusPajak.telat) return true;

          if (filter == FilterPajak.warning &&
              status == StatusPajak.warning) return true;

          return false;
        }).toList();
        // =====================
        // HITUNG RINGKASAN
        // =====================
        int jumlahTelat = 0;
        int jumlahWarning = 0;

        for (final asset in assets) {
          if (asset.kategori != "Kendaraan") continue;
          if (asset.pajakTahunanTerakhir == null) continue;

          final status =
              hitungStatusPajak(asset.pajakTahunanTerakhir!);

          if (status == StatusPajak.telat) jumlahTelat++;
          if (status == StatusPajak.warning) jumlahWarning++;
        }

        // =====================
        // SORTING
        // =====================
        assets.sort((a, b) {
          if (a.kategori != "Kendaraan" && b.kategori == "Kendaraan") return 1;
          if (a.kategori == "Kendaraan" && b.kategori != "Kendaraan") return -1;

          StatusPajak? sa;
          StatusPajak? sb;

          if (a.kategori == "Kendaraan" &&
              a.pajakTahunanTerakhir != null) {
            sa = hitungStatusPajak(a.pajakTahunanTerakhir!);
          }

          if (b.kategori == "Kendaraan" &&
              b.pajakTahunanTerakhir != null) {
            sb = hitungStatusPajak(b.pajakTahunanTerakhir!);
          }

          if (sa == null && sb == null) return 0;
          if (sa == null) return 1;
          if (sb == null) return -1;

          return prioritasStatus(sa) - prioritasStatus(sb);
        });

        return Scaffold(
          appBar: AppBar(
            title: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari aset...',
                border: InputBorder.none,
              ),
              onChanged: (value) {
                setState(() {
                  keyword = value;
                });
              },
            ),
            actions: [
              if (jumlahTelat > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Chip(
                    backgroundColor: Colors.red.shade100,
                    label: Text(
                      "TELAT: $jumlahTelat",
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              if (jumlahWarning > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Chip(
                    backgroundColor: Colors.orange.shade100,
                    label: Text(
                      "WARNING: $jumlahWarning",
                      style: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              PopupMenuButton<FilterPajak>(
                icon: const Icon(Icons.filter_alt),
                onSelected: (value) {
                  setState(() {
                    filter = value;
                  });
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: FilterPajak.semua,
                    child: Text("Semua"),
                  ),
                  PopupMenuItem(
                    value: FilterPajak.telat,
                    child: Text("TELAT"),
                  ),
                  PopupMenuItem(
                    value: FilterPajak.warning,
                    child: Text("WARNING"),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  Session.isPengurusBarang = false;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (_) => false,
                  );
                },
              ),
            ],
          ),
          floatingActionButton: widget.isPengurusBarang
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
          body: assets.isEmpty
              ? const Center(child: Text("Belum ada data aset"))
              : ListView.builder(
                  itemCount: assets.length,
                  itemBuilder: (context, index) {
                    final asset = assets[index];

                    StatusPajak? tahunan;
                    StatusPajak? limaTahunan;

                    if (asset.kategori == "Kendaraan") {
                      if (asset.pajakTahunanTerakhir != null) {
                        tahunan = hitungStatusPajak(
                            asset.pajakTahunanTerakhir!);
                      }
                      if (asset.pajakLimaTahunanTerakhir != null) {
                        limaTahunan = hitungStatusPajak(
                            asset.pajakLimaTahunanTerakhir!);
                      }
                    }

                    return Card(
                      child: ListTile(
                        title: Text(asset.nama),
                        subtitle: Text(
                            "${asset.kategori} - ${asset.pemegang}"),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailAssetPage(
                                asset: asset,
                                isPengurusBarang:
                                    widget.isPengurusBarang,
                              ),
                            ),
                          );
                        },
                        trailing: asset.kategori == "Kendaraan"
                            ? Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                crossAxisAlignment:
                                    CrossAxisAlignment.end,
                                children: [
                                  if (tahunan != null)
                                    badgeStatusPajak(tahunan),
                                  if (limaTahunan != null)
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(top: 4),
                                      child: badgeStatusPajak(
                                          limaTahunan),
                                    ),
                                ],
                              )
                            : null,
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
