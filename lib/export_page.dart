import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

class ExportPage extends StatefulWidget {
  final String userId;
  const ExportPage({Key? key, required this.userId}) : super(key: key);

  @override
  State<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<ExportPage> {
  bool loading = false;
  String filter = 'day';

  Future<void> downloadPdf() async {
    setState(() => loading = true);

    final permission = await Permission.storage.request();
    // if (!permission.isGranted) {
    //   showMsg("Izin storage ditolak");
    //   setState(() => loading = false);
    //   return;
    // }

    final url =
        "https://sttpu-jakarta.my.id/api/exportpdf/user/${widget.userId}?type=$filter";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final dir = Directory('/storage/emulated/0/Download');
        if (!dir.existsSync()) {
          dir.createSync(recursive: true);
        }

        final file = File(
          '${dir.path}/laporan_${filter}_${DateTime.now().millisecondsSinceEpoch}.pdf',
        );

        await file.writeAsBytes(response.bodyBytes);

        showMsg("PDF berhasil di-download ke Folder Download");
      } else {
        showMsg("Gagal download PDF");
      }
    } catch (e) {
      showMsg("Terjadi kesalahan koneksi");
    }

    setState(() => loading = false);
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Export Laporan"),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Card(
          elevation: 6,
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.picture_as_pdf,
                  size: 80,
                  color: Colors.red,
                ),
                const SizedBox(height: 15),
                const Text(
                  "Export Laporan Sampah",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Pilih periode laporan lalu download PDF",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 25),

                /// FILTER
                DropdownButtonFormField<String>(
                  value: filter,
                  items: const [
                    DropdownMenuItem(value: 'day', child: Text("Per Hari")),
                    DropdownMenuItem(value: 'week', child: Text("Per Minggu")),
                    DropdownMenuItem(value: 'month', child: Text("Per Bulan")),
                  ],
                  onChanged: (v) => setState(() => filter = v!),
                  decoration: const InputDecoration(
                    labelText: "Filter Waktu",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.filter_alt),
                  ),
                ),

                const SizedBox(height: 30),

                /// BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.download),
                    label: Text(
                      loading ? "Memproses..." : "Download PDF",
                      style: const TextStyle(fontSize: 16),
                    ),
                    onPressed: loading ? null : downloadPdf,
                  ),
                ),

                if (loading) ...[
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}
