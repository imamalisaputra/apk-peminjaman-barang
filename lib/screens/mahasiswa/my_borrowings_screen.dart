import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/borrowing_model.dart';
import '../../models/item_model.dart';
import '../../services/borrowing_service.dart';
import '../../services/item_service.dart';

class MyBorrowingsScreen extends StatelessWidget {
  const MyBorrowingsScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'returned':
        return Colors.blueGrey;
      default: // pending
        return Colors.orange;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      case 'returned':
        return 'Dikembalikan';
      default:
        return 'Menunggu (pending)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final borrowingService = BorrowingService();
    final itemService = ItemService();

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('User tidak ditemukan. Silakan login ulang.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peminjaman Saya'),
      ),
      body: StreamBuilder<List<BorrowingModel>>(
        stream: borrowingService.getBorrowingsByUser(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final borrows = snapshot.data!;
          if (borrows.isEmpty) {
            return const Center(child: Text('Belum ada peminjaman'));
          }

          return ListView.builder(
            itemCount: borrows.length,
            itemBuilder: (context, index) {
              final b = borrows[index];

              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  title: FutureBuilder<ItemModel?>(
                    future: itemService.getItemById(b.itemId),
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const Text('Memuat nama peralatan...');
                      }
                      final item = snap.data;
                      return Text(item?.name ?? 'Peralatan tidak ditemukan');
                    },
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _statusText(b.status),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _statusColor(b.status),
                        ),
                      ),
                      Text(
                        'Pinjam: ${b.startDate.day}/${b.startDate.month}/${b.startDate.year}',
                      ),
                      Text(
                        'Kembali: ${b.endDate.day}/${b.endDate.month}/${b.endDate.year}',
                      ),
                      Text('Alasan: ${b.reason}'),
                    ],
                  ),
                  isThreeLine: true,
                  // 👉 tombol di sebelah kanan
                  trailing: _buildTrailing(context, borrowingService, b),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// trailing di ListTile: tergantung status peminjaman
  Widget _buildTrailing(
    BuildContext context,
    BorrowingService borrowingService,
    BorrowingModel borrow,
  ) {
    // Jika masih pending → tidak bisa apa-apa
    if (borrow.status == 'pending') {
      return const SizedBox.shrink();
    }

    // Jika sudah dikembalikan / ditolak → hanya teks status
    if (borrow.status == 'returned' || borrow.status == 'rejected') {
      return const SizedBox.shrink();
    }

    // Kalau status APPROVED → tampilkan tombol "Kembalikan"
    if (borrow.status == 'approved') {
      return TextButton.icon(
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Kembalikan Barang'),
              content: const Text(
                  'Yakin ingin menandai peminjaman ini sebagai sudah dikembalikan?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text(
                    'Ya, Kembalikan',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ),
              ],
            ),
          );

          if (confirm != true) return;

          try {
            await borrowingService.markReturned(borrow);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content:
                        Text('Berhasil menandai barang sebagai dikembalikan')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal mengembalikan barang: $e')),
              );
            }
          }
        },
        icon: const Icon(Icons.keyboard_return),
        label: const Text('Kembalikan'),
      );
    }

    return const SizedBox.shrink();
  }
}
