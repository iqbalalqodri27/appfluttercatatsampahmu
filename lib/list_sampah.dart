import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'config/api.dart';
import 'detail_sampah_page.dart';
import 'logout.dart';

class ListSampahPage extends StatefulWidget {
  final String userId;
  const ListSampahPage({super.key, required this.userId});

  @override
  State<ListSampahPage> createState() => _ListSampahPageState();
}

class _ListSampahPageState extends State<ListSampahPage> {
  List data = [];
  bool isLoading = false;
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Color getKategoriColor(String kategori) {
    switch (kategori.toLowerCase()) {
      case "sampah makanan":
        return Colors.green.shade50;
      case "sampah taman":
        return Colors.lightGreen.shade50;
      case "kayu":
        return Colors.brown.shade50;
      case "kertas karton dan kardus":
        return Colors.orange.shade50;
      case "plastik - lembaran":
        return Colors.blue.shade50;
      case "plastik - kerasan":
        return Colors.blue.shade100;
      case "logam":
        return Colors.grey.shade200;
      case "kaca":
        return Colors.cyan.shade50;
      case "sampah b3":
        return Colors.red.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  Future<void> fetchData() async {
    setState(() => isLoading = true);
    final tanggal = DateFormat('yyyy-MM-dd').format(selectedDate);
    final url = "${Api.list}/${widget.userId}?date=$tanggal";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final res = jsonDecode(response.body);
        data = res['data'] ?? [];
      }
    } catch (e) {
      debugPrint("Error: $e");
    }

    setState(() => isLoading = false);
  }

  Future<void> pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      selectedDate = picked;
      fetchData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("List Sampah"),
        backgroundColor: const Color(0xFF2A8BC4),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          )
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Image.asset('assets/images/logo1.png', width: 180),
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(DateFormat('dd MMM yyyy').format(selectedDate)),
              onPressed: pilihTanggal,
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : data.isEmpty
                    ? const Center(child: Text("Tidak ada data"))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: data.length,
                        itemBuilder: (context, index) {
                          final item = data[index];
                          final foto = item['foto'] ?? "";

                          return Card(
                            color: getKategoriColor(item['kategori'] ?? ""),
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            margin: const EdgeInsets.only(bottom: 14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DetailSampahPage(data: item),
                                  ),
                                );

                                if (result == true) {
                                  fetchData();
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: foto.isNotEmpty
                                          ? Image.network(
                                              foto,
                                              width: 90,
                                              height: 90,
                                              fit: BoxFit.cover,
                                            )
                                          : Container(
                                              width: 90,
                                              height: 90,
                                              color: Colors.grey[300],
                                              child: const Icon(
                                                  Icons.image_not_supported),
                                            ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['nama_sampah'] ?? "-",
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(item['kategori'] ?? "-"),
                                          const SizedBox(height: 4),
                                          Text(
                                            item['waktu'] ?? "",
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.arrow_forward_ios,
                                        size: 16)
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
