import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'config/api.dart';
import 'logout.dart';

class InputSampahPage extends StatefulWidget {
  final String userId;
  final String namaUser;

  const InputSampahPage({
    Key? key,
    required this.userId,
    required this.namaUser,
  }) : super(key: key);

  @override
  State<InputSampahPage> createState() => _InputSampahPageState();
}

class _InputSampahPageState extends State<InputSampahPage> {
  final _formKey = GlobalKey<FormState>();

  final nisController = TextEditingController();
  final namaController = TextEditingController();
  final kelasController = TextEditingController();
  final namaSampahController = TextEditingController();

  String? kategori;
  File? foto;
  bool isLoading = false;

  final picker = ImagePicker();

  final List<String> kategoriList = [
    "Sampah Makanan",
    "Sampah Taman",
    "Kayu",
    "Kertas Karton dan Kardus",
    "Plastik - Lembaran",
    "Plastik - Kerasan",
    "Logam",
    "Kain dan Produk Tekstil",
    "Karet dan Kulit",
    "Kaca",
    "Sampah B3",
  ];

  @override
  void initState() {
    super.initState();
    namaController.text = widget.namaUser; // AUTO ISI NAMA USER
  }

  // ================= PILIH FOTO =================
  Future<void> pilihFoto(ImageSource source) async {
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 75,
    );

    if (picked != null) {
      setState(() => foto = File(picked.path));
    }
  }

  // ================= SIMPAN DATA =================
  Future<void> simpanData() async {
    if (!_formKey.currentState!.validate()) return;

    if (foto == null) {
      showMsg("Foto wajib diisi");
      return;
    }

    setState(() => isLoading = true);

    try {
      final request = http.MultipartRequest(
        "POST",
        Uri.parse(Api.sampahStore),
      );

      request.fields.addAll({
        "user_id": widget.userId,
        "nis": nisController.text,
        "nama": namaController.text,
        "kelas": kelasController.text,
        "kategori": kategori!,
        "nama_sampah": namaSampahController.text,
        "waktu": DateTime.now().toIso8601String(),
      });

      request.files.add(
        await http.MultipartFile.fromPath("foto", foto!.path),
      );

      final response = await request.send();

      if (response.statusCode == 200 || response.statusCode == 201) {
        _resetForm();
        showMsg("✅ Data berhasil disimpan");
      } else {
        showMsg("❌ Gagal menyimpan data");
      }
    } catch (e) {
      showMsg("❌ Tidak dapat terhubung ke server");
    }

    setState(() => isLoading = false);
  }

  void _resetForm() {
    nisController.clear();
    kelasController.clear();
    namaSampahController.clear();
    setState(() {
      kategori = null;
      foto = null;
    });
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  InputDecoration inputStyle(String label, IconData icon,
      {bool readOnly = false}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: readOnly,
      fillColor: readOnly ? Colors.grey.shade200 : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Input Data Sampah"),
        backgroundColor: const Color.fromARGB(255, 42, 139, 196),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 6,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Icon(Icons.recycling, size: 80, color: Colors.green),
                  const SizedBox(height: 10),
                  const Text(
                    "Form Input Sampah",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 25),
                  TextFormField(
                    controller: nisController,
                    decoration: inputStyle("NIS", Icons.badge),
                    validator: (v) => v!.isEmpty ? "NIS wajib diisi" : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: namaController,
                    readOnly: true,
                    decoration: inputStyle(
                      "Nama",
                      Icons.person,
                      readOnly: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: kelasController,
                    decoration: inputStyle("Kelas", Icons.class_),
                    validator: (v) => v!.isEmpty ? "Kelas wajib diisi" : null,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: kategori,
                    decoration: inputStyle("Kategori", Icons.category),
                    items: kategoriList
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => kategori = v),
                    validator: (v) =>
                        v == null ? "Kategori wajib dipilih" : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: namaSampahController,
                    decoration: inputStyle("Nama Sampah", Icons.delete_sweep),
                    validator: (v) =>
                        v!.isEmpty ? "Nama sampah wajib diisi" : null,
                  ),
                  const SizedBox(height: 20),
                  foto == null
                      ? const Text("Belum ada foto")
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            foto!,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.camera_alt),
                        label: const Text("Kamera"),
                        onPressed: () => pilihFoto(ImageSource.camera),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.image),
                        label: const Text("Galeri"),
                        onPressed: () => pilihFoto(ImageSource.gallery),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : simpanData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "SIMPAN DATA",
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
