import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/asset.dart';
import 'form_asset.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Asset>('assets');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Monitoring Asset"),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormAsset()),
          );
        },
        child: const Icon(Icons.add),
      ),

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

              return Card(
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FormAsset(editAsset: asset),
                      ),
                    );
                  },
                  title: Text(asset.nama),
                  subtitle: Text("${asset.kategori} - ${asset.pemegang}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => asset.delete(),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
