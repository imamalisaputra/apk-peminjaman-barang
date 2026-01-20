import 'package:flutter/material.dart';
import '../../models/item_model.dart';
import '../../services/item_service.dart';

class EditItemScreen extends StatefulWidget {
  final ItemModel item;
  const EditItemScreen({super.key, required this.item});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  late TextEditingController nameC;
  late TextEditingController typeC;
  late TextEditingController quantityC;
  late TextEditingController descC;

  final itemService = ItemService();

  @override
  void initState() {
    super.initState();
    nameC = TextEditingController(text: widget.item.name);
    typeC = TextEditingController(text: widget.item.type);
    quantityC = TextEditingController(text: widget.item.quantity.toString());
    descC = TextEditingController(text: widget.item.description);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Peralatan")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _inputField(nameC, "Nama Peralatan"),
            _inputField(typeC, "Jenis Peralatan"),
            _inputField(quantityC, "Jumlah", number: true),
            _inputField(descC, "Deskripsi"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final updated = ItemModel(
                  id: widget.item.id,
                  name: nameC.text,
                  type: typeC.text,
                  quantity: int.tryParse(quantityC.text) ?? 0,
                  description: descC.text,
                );
                itemService.updateItem(widget.item.id, updated);
                Navigator.pop(context);
              },
              child: const Text("Update"),
            )
          ],
        ),
      ),
    );
  }

  Widget _inputField(TextEditingController c, String label, {bool number = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
