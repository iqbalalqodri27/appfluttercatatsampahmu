import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'config/api.dart';
import 'logout.dart';

class DetailSampahPage extends StatelessWidget {
  final Map data;
  const DetailSampahPage({super.key, required this.data});

  Future<void> confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text(
            "Yakin ingin menghapus data ini?\nData tidak dapat dikembalikan."),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey),
            child: const Text("Ya, Hapus"),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );

    if (result == true) {
      deleteData(context);
    }
  }

  Future<void> deleteData(BuildContext context) async {
    try {
      final response = await http.delete(
        Uri.parse("${Api.baseUrl}/sampah/${data['id']}"),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Data berhasil dihapus")),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint("Delete error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final foto = data['foto'] ?? "";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Sampah"),
        backgroundColor: const Color(0xFF2A8BC4),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Image.asset('assets/images/logo1.png', width: 180),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: foto.isNotEmpty
                  ? Image.network(
                      foto,
                      height: 260,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 260,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported, size: 80),
                    ),
            ),
            const SizedBox(height: 20),
            Text(
              data['nama_sampah'] ?? "-",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            detailItem("Kategori", data['kategori']),
            detailItem("NIS", data['nis']),
            detailItem("Nama", data['nama']),
            detailItem("Kelas", data['kelas']),
            detailItem("Waktu", data['waktu']),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text("Hapus Data"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => confirmDelete(context),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget detailItem(String title, dynamic value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text(value?.toString() ?? "-", style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}
