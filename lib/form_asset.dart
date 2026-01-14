import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/asset.dart';
import 'package:uuid/uuid.dart';

class FormAsset extends StatefulWidget {
  final Asset? editAsset;  // <-- tambahan untuk mode edit

  const FormAsset({super.key, this.editAsset});

  @override
  State<FormAsset> createState() => _FormAssetState();
}

class _FormAssetState extends State<FormAsset> {
  final namaC = TextEditingController();
  final pemegangC = TextEditingController();
  final nopolC = TextEditingController();

  String kategori = "Laptop";
  final uuid = const Uuid();

  // ===== KHUSUS KENDARAAN =====
  DateTime? pajakTahunanTerakhir;
  DateTime? pajakLimaTahunanTerakhir;

    @override
  void initState() {
    super.initState();

    final asset = widget.editAsset;
    if (asset != null) {
      namaC.text = asset.nama;
      pemegangC.text = asset.pemegang;
      kategori = asset.kategori;

      nopolC.text = asset.nomorPolisi ?? '';
      pajakTahunanTerakhir = asset.pajakTahunanTerakhir;
      pajakLimaTahunanTerakhir = asset.pajakLimaTahunanTerakhir;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editAsset == null ? "Tambah Asset" : "Edit Asset"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: namaC,
              decoration: const InputDecoration(labelText: "Nama Asset"),
            ),

            DropdownButtonFormField(
              initialValue: kategori,
              items: const [
                DropdownMenuItem(value: "Laptop", child: Text("Laptop")),
                DropdownMenuItem(value: "Kendaraan", child: Text("Kendaraan")),
                DropdownMenuItem(value: "Furniture", child: Text("Furniture")),
              ],
              onChanged: (v) => setState(() => kategori = v!),
            ),

            TextField(
              controller: pemegangC,
              decoration: const InputDecoration(labelText: "Pemegang Asset"),
            ),
            if (kategori == "Kendaraan") ...[
              const SizedBox(height: 16),
              const Text(
                "Data Pajak Kendaraan",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nopolC,
                decoration: const InputDecoration(
                  labelText: "Nomor Polisi",
                  hintText: "Contoh: AG 1234 XX",
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text(
                  pajakTahunanTerakhir == null
                      ? "Pilih Pajak Tahunan Terakhir"
                      : "Pajak Tahunan: ${pajakTahunanTerakhir!.toLocal().toString().split(' ')[0]}",
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );

                  if (picked != null) {
                    setState(() => pajakTahunanTerakhir = picked);
                  }
                },
              ),

              ListTile(
                title: Text(
                  pajakLimaTahunanTerakhir == null
                      ? "Pilih Pajak 5 Tahunan Terakhir"
                      : "Pajak 5 Tahunan: ${pajakLimaTahunanTerakhir!.toLocal().toString().split(' ')[0]}",
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );

                  if (picked != null) {
                    setState(() => pajakLimaTahunanTerakhir = picked);
                  }
                },
              ),
            ],

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                // VALIDASI UMUM
                if (namaC.text.isEmpty || pemegangC.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Nama dan pemegang wajib diisi")),
                  );
                  return;
                }

                // VALIDASI KHUSUS KENDARAAN
                if (kategori == "Kendaraan") {
                  if (nopolC.text.isEmpty ||
                      pajakTahunanTerakhir == null ||
                      pajakLimaTahunanTerakhir == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Nomor polisi dan data pajak kendaraan wajib diisi",
                        ),
                      ),
                    );
                    return;
                  }
                }

                final box = Hive.box<Asset>('assets');

                if (widget.editAsset == null) {
                  // TAMBAH
                  final asset = Asset(
                    id: uuid.v4(),
                    nama: namaC.text,
                    kategori: kategori,
                    pemegang: pemegangC.text,
                    nomorPolisi: kategori == "Kendaraan" ? nopolC.text : null,
                    pajakTahunanTerakhir:
                        kategori == "Kendaraan" ? pajakTahunanTerakhir : null,
                    pajakLimaTahunanTerakhir:
                        kategori == "Kendaraan" ? pajakLimaTahunanTerakhir : null,
                  );

                  box.add(asset);
                } else {
                  // EDIT
                  final asset = widget.editAsset!;
                  asset
                    ..nama = namaC.text
                    ..kategori = kategori
                    ..pemegang = pemegangC.text
                    ..nomorPolisi =
                        kategori == "Kendaraan" ? nopolC.text : null
                    ..pajakTahunanTerakhir =
                        kategori == "Kendaraan" ? pajakTahunanTerakhir : null
                    ..pajakLimaTahunanTerakhir =
                        kategori == "Kendaraan" ? pajakLimaTahunanTerakhir : null;

                  asset.save();
                }

                Navigator.pop(context);
              },
              child: Text(
                widget.editAsset == null ? "Simpan" : "Update",
              ),
            )
          ],
        ),
      ),
    );
  }
}
