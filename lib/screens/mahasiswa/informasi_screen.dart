import 'package:flutter/material.dart';

class InformasiScreen extends StatelessWidget {
  const InformasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Informasi Aplikasi'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: const [
            Text(
              'Tentang SPPK',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'SPPK (Sistem Peminjaman Peralatan Kampus) adalah aplikasi '
              'yang digunakan untuk mengelola peminjaman peralatan seperti '
              'kamera, laptop, proyektor, dan peralatan lab oleh mahasiswa.',
            ),
            SizedBox(height: 24),
            Text(
              'Panduan Singkat:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text('1. Buka menu "Daftar Barang" untuk melihat peralatan yang tersedia.'),
            Text('2. Pilih barang dan ajukan peminjaman dengan mengisi form.'),
            Text('3. Cek status peminjaman di menu "Peminjaman Saya".'),
            Text('4. Kembalikan barang tepat waktu sesuai tanggal yang disetujui.'),
            SizedBox(height: 24),
            Text(
              'Jika ada kendala, silakan hubungi petugas laboratorium atau admin program studi.',
            ),
          ],
        ),
      ),
    );
  }
}
