import 'package:flutter/material.dart';
import '../../services/item_service.dart';
import '../../models/item_model.dart';
import 'add_item_screen.dart';
import 'edit_item_screen.dart';

class AdminItemsScreen extends StatelessWidget {
  const AdminItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final itemService = ItemService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Kelola Peralatan"),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddItemScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<ItemModel>>(
        stream: itemService.getItems(), // ✅ HARUS COCOK DENGAN ItemService
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Terjadi error"));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;

          if (items.isEmpty) {
            return const Center(child: Text("Belum ada peralatan"));
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              return Card(
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text("${item.type} • Stok: ${item.quantity}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditItemScreen(item: item),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          itemService.deleteItem(item.id);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
