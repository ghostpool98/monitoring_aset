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
  String kategori = "Laptop";
  final uuid = const Uuid();

  @override
  void initState() {
    super.initState();

    // Jika edit mode, isi otomatis
    if (widget.editAsset != null) {
      namaC.text = widget.editAsset!.nama;
      pemegangC.text = widget.editAsset!.pemegang;
      kategori = widget.editAsset!.kategori;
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
              value: kategori,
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

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                final box = Hive.box<Asset>('assets');

                if (widget.editAsset == null) {
                  // Tambah aset baru
                  final asset = Asset(
                    id: uuid.v4(),
                    nama: namaC.text,
                    kategori: kategori,
                    pemegang: pemegangC.text,
                  );

                  box.add(asset);
                } else {
                  // Edit aset lama
                  widget.editAsset!
                    ..nama = namaC.text
                    ..kategori = kategori
                    ..pemegang = pemegangC.text
                    ..save();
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
