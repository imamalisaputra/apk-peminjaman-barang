import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/borrowing_service.dart';
import '../../services/user_service.dart';
import '../../services/item_service.dart';

import '../auth/login_screen.dart';
import 'admin_items_screen.dart';
import 'admin_mahasiswa_screen.dart';
import 'admin_borrowings_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final borrowingService = BorrowingService();
    final userService = UserService();
    final itemService = ItemService();

    return Scaffold(
      backgroundColor: const Color(0xfff6f8fb),
      appBar: AppBar(
        title: const Text("Dashboard Admin "),
        elevation: 0,
      ),

      // ================= DRAWER =================
      drawer: Drawer(
        child: Column(
          children: [
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              accountName: Text("Admin"),
              accountEmail: Text("admin@gmail.com"),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  "A",
                  style: TextStyle(fontSize: 24, color: Colors.blue),
                ),
              ),
            ),

            _drawerItem(
              icon: Icons.dashboard,
              text: "Dashboard",
              onTap: () => Navigator.pop(context),
            ),
            _drawerItem(
              icon: Icons.inventory_2,
              text: "Kelola Peralatan",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminItemsScreen(),
                  ),
                );
              },
            ),
            _drawerItem(
              icon: Icons.people,
              text: "Data Mahasiswa",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminMahasiswaScreen(),
                  ),
                );
              },
            ),
            _drawerItem(
              icon: Icons.assignment,
              text: "Daftar Peminjaman",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminBorrowingsScreen(),
                  ),
                );
              },
            ),

            const Spacer(),
            const Divider(),

            // ===== LOGOUT =====
            _drawerItem(
              icon: Icons.logout,
              text: "Logout",
              onTap: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();

                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),

      // ================= BODY =================
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Map<String, int>>(
          future: borrowingService.getBorrowingStats(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final stats = snapshot.data!;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Selamat datang, Admin 👋",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ================= STAT CARDS =================
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      // TOTAL PERALATAN
                      _DashboardCard(
                        title: "Total Peralatan",
                        color: Colors.blue,
                        icon: Icons.inventory,
                        valueWidget: FutureBuilder<int>(
                          future: itemService.getTotalItems(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const Text("-");
                            return _bigText(snapshot.data.toString());
                          },
                        ),
                      ),

                      // PEMINJAMAN AKTIF
                      _DashboardCard(
                        title: "Peminjaman Aktif",
                        color: Colors.green,
                        icon: Icons.assignment,
                        valueWidget:
                            _bigText(stats['approved']!.toString()),
                      ),

                      // MENUNGGU PERSETUJUAN (FIX)
                      _DashboardCard(
                        title: "Menunggu Persetujuan",
                        color: Colors.orange,
                        icon: Icons.hourglass_bottom,
                        valueWidget:
                            _bigText(stats['pending']!.toString()),
                      ),

                      // MAHASISWA TERDAFTAR
                      _DashboardCard(
                        title: "Mahasiswa Terdaftar",
                        color: Colors.purple,
                        icon: Icons.people,
                        valueWidget: FutureBuilder<int>(
                          future: userService.getTotalMahasiswa(),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const Text("-");
                            return _bigText(snapshot.data.toString());
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ================= CHART =================
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Peminjaman",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _BarChart(
                              value: stats['approved']!.toDouble() * 10,
                              color: Colors.blue,
                              label: "Dipinjam",
                            ),
                            _BarChart(
                              value: stats['returned']!.toDouble() * 10,
                              color: Colors.green,
                              label: "Dikembalikan",
                            ),
                            _BarChart(
                              value: stats['rejected']!.toDouble() * 10,
                              color: Colors.red,
                              label: "Ditolak",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ================= HELPER =================

Text _bigText(String value) => Text(
      value,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );

Widget _drawerItem({
  required IconData icon,
  required String text,
  required VoidCallback onTap,
}) {
  return ListTile(
    leading: Icon(icon),
    title: Text(text),
    onTap: onTap,
  );
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final Widget valueWidget;
  final Color color;
  final IconData icon;

  const _DashboardCard({
    required this.title,
    required this.valueWidget,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          const Spacer(),
          valueWidget,
          Text(title, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final double value;
  final Color color;
  final String label;

  const _BarChart({
    required this.value,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: value,
            width: 26,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
