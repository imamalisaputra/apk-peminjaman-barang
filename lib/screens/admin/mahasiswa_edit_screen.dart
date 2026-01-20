import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';

class MahasiswaEditScreen extends StatefulWidget {
  final UserModel mahasiswa;

  const MahasiswaEditScreen({super.key, required this.mahasiswa});

  @override
  State<MahasiswaEditScreen> createState() => _MahasiswaEditScreenState();
}

class _MahasiswaEditScreenState extends State<MahasiswaEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaC;
  late TextEditingController _emailC;
  bool _loading = false;

  final _userService = UserService();

  @override
  void initState() {
    super.initState();
    _namaC = TextEditingController(text: widget.mahasiswa.name);
    _emailC = TextEditingController(text: widget.mahasiswa.email);
  }

  @override
  void dispose() {
    _namaC.dispose();
    _emailC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final updated = widget.mahasiswa.copyWith(
        name: _namaC.text.trim(),
        email: _emailC.text.trim(),
      );

      await _userService.updateUser(widget.mahasiswa.id, updated);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data mahasiswa diperbarui')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah mahasiswa: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Mahasiswa'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _namaC,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailC,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Email tidak boleh kosong';
                  if (!v.contains('@')) return 'Format email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Perubahan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
