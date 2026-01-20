import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/item_service.dart';
import '../../models/item_model.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameC = TextEditingController();
  final _typeC = TextEditingController();
  final _quantityC = TextEditingController();
  final _descriptionC = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final itemService = ItemService();

  File? selectedImage;
  bool loading = false;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        selectedImage = File(picked.path);
      });
    }
  }

  Future<void> saveItem() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      // UPLOAD GAMBAR JIKA ADA
      String? imageUrl;

      if (selectedImage != null) {
        imageUrl = await itemService.uploadImage(selectedImage!);
      }

      final newItem = ItemModel(
        id: "",
        name: _nameC.text.trim(),
        type: _typeC.text.trim(),
        quantity: int.parse(_quantityC.text.trim()),
        description: _descriptionC.text.trim(),
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
      );

      await itemService.addItem(newItem);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Barang berhasil ditambahkan")),
      );

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Barang")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // FOTO BARANG
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.black26),
                  ),
                  child: selectedImage == null
                      ? const Center(
                          child: Text("Pilih Foto Barang"),
                        )
                      : Image.file(selectedImage!, fit: BoxFit.cover),
                ),
              ),

              const SizedBox(height: 16),

              // NAME
              TextFormField(
                controller: _nameC,
                decoration: const InputDecoration(
                  labelText: "Nama Barang",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Nama tidak boleh kosong" : null,
              ),

              const SizedBox(height: 16),

              // TYPE
              TextFormField(
                controller: _typeC,
                decoration: const InputDecoration(
                  labelText: "Tipe Barang",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Tipe tidak boleh kosong" : null,
              ),

              const SizedBox(height: 16),

              // QUANTITY
              TextFormField(
                controller: _quantityC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Jumlah Stok",
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Masukkan stok barang";
                  if (int.tryParse(v) == null) return "Harus angka";
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // DESCRIPTION
              TextFormField(
                controller: _descriptionC,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Deskripsi Barang",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: loading ? null : saveItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                  ),
                  child: loading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          "SIMPAN",
                          style: TextStyle(
                            letterSpacing: 1,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
