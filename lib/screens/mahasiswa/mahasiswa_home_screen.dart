import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../mahasiswa/items_list_screen.dart';
import '../mahasiswa/my_borrowings_screen.dart';
import '../mahasiswa/informasi_screen.dart';
import '../auth/settings_screen.dart';


class MahasiswaHomeScreen extends StatelessWidget {
  const MahasiswaHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('User tidak ditemukan. Silakan login ulang.'),
        ),
      );
    }

    final userDocStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots();

    return Scaffold(
      backgroundColor: const Color(0xfff6f8fb),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: userDocStream,
          builder: (context, snapshot) {
            String namaMahasiswa = 'Mahasiswa';

            if (snapshot.hasData && snapshot.data!.data() != null) {
              final data = snapshot.data!.data()!;
              namaMahasiswa = data['name'] ?? 'Mahasiswa';
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// ================= HEADER =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: 'Hi, ',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                          ),
                          children: [
                            TextSpan(
                              text: namaMahasiswa,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                     IconButton(
  icon: const Icon(Icons.settings),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SettingsScreen(),
      ),
    );
  },
),

                    ],
                  ),

                  const SizedBox(height: 30),

                  /// ================= LOGO =================
                  Center(
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/logo_sppk.png',
                          height: 150,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  /// ================= MENU =================
                  _menuCard(
                    icon: Icons.inventory_2_outlined,
                    label: 'Daftar Barang',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ItemsListScreen(),
                        ),
                      );
                    },
                  ),

                  _menuCard(
                    icon: Icons.assignment_outlined,
                    label: 'Peminjaman Saya',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyBorrowingsScreen(),
                        ),
                      );
                    },
                  ),

                  _menuCard(
                    icon: Icons.info_outline,
                    label: 'Informasi',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const InformasiScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// ================= MENU CARD =================
  Widget _menuCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          height: 65,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [
                Color(0xff0f2027),
                Color(0xff203a43),
                Color(0xff2c5364),
              ],
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 20),
              Icon(icon, color: Colors.white),
              const SizedBox(width: 16),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
