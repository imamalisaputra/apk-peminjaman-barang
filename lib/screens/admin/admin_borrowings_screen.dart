import 'package:flutter/material.dart';
import '../../models/borrowing_model.dart';
import '../../services/borrowing_service.dart';
import '../../services/item_service.dart';
import '../../models/item_model.dart';

class AdminBorrowingsScreen extends StatelessWidget {
  const AdminBorrowingsScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'returned':
        return Colors.blueGrey;
      default:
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
    final borrowingService = BorrowingService();
    final itemService = ItemService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Peminjaman"),
      ),
      body: StreamBuilder<List<BorrowingModel>>(
        stream: borrowingService.getAllBorrowings(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Terjadi error"));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final borrows = snapshot.data!;
          if (borrows.isEmpty) {
            return const Center(child: Text("Belum ada peminjaman"));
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
                        return const Text("Memuat peralatan...");
                      }
                      final item = snap.data;
                      return Text(item?.name ?? "Peralatan tidak ditemukan");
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
                          "Pinjam: ${b.startDate.day}/${b.startDate.month}/${b.startDate.year}"),
                      Text(
                          "Kembali: ${b.endDate.day}/${b.endDate.month}/${b.endDate.year}"),
                      Text("Alasan: ${b.reason}"),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: _buildActionButtons(
                    context,
                    borrowingService: borrowingService,
                    borrow: b,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context, {
    required BorrowingService borrowingService,
    required BorrowingModel borrow,
  }) {
    // STATUS PENDING → bisa approve / reject
    if (borrow.status == 'pending') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Setujui',
            icon: const Icon(Icons.check, color: Colors.green),
            onPressed: () async {
              try {
                await borrowingService.approveBorrowing(borrow);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Peminjaman disetujui, stok berkurang')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyetujui: $e')),
                  );
                }
              }
            },
          ),
          IconButton(
            tooltip: 'Tolak',
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () async {
              await borrowingService.updateStatus(borrow.id, 'rejected');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Peminjaman ditolak')),
                );
              }
            },
          ),
        ],
      );
    }

    // STATUS APPROVED → bisa tandai dikembalikan
    if (borrow.status == 'approved') {
      return IconButton(
        tooltip: 'Tandai dikembalikan',
        icon: const Icon(Icons.keyboard_return, color: Colors.blueGrey),
        onPressed: () async {
          try {
            await borrowingService.markReturned(borrow);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Barang dikembalikan, stok bertambah')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Gagal mengubah status: $e')),
              );
            }
          }
        },
      );
    }

    // STATUS REJECTED / RETURNED → hanya tampilkan teks saja
    return Text(
      _statusText(borrow.status),
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: _statusColor(borrow.status),
      ),
    );
  }
}
