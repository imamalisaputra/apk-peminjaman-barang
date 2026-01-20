import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/item_model.dart';

class ItemService {
  final CollectionReference _items =
      FirebaseFirestore.instance.collection('items');

  /// STREAM semua item (dipakai untuk list barang)
  Stream<List<ItemModel>> getItems() {
    return _items
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        return ItemModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  /// AMBIL 1 ITEM by ID (dipakai di MyBorrowingsScreen)
  Future<ItemModel?> getItemById(String id) async {
    final doc = await _items.doc(id).get();

    if (!doc.exists) return null;

    return ItemModel.fromMap(
      doc.id,
      doc.data() as Map<String, dynamic>,
    );
  }

  /// TAMBAH ITEM BARU
  Future<void> addItem(ItemModel item) async {
    await _items.add(item.toMap());
  }

  /// UPDATE ITEM
  Future<void> updateItem(String id, ItemModel item) async {
    await _items.doc(id).update(item.toMap());
  }

  /// HAPUS ITEM
  Future<void> deleteItem(String id) async {
    await _items.doc(id).delete();
  }

  /// UPLOAD GAMBAR KE FIREBASE STORAGE
  Future<String> uploadImage(File image) async {
    final fileName = DateTime.now().millisecondsSinceEpoch.toString();

    final ref = FirebaseStorage.instance
        .ref()
        .child('item_images')
        .child('$fileName.jpg');

    await ref.putFile(image);

    final url = await ref.getDownloadURL();
    return url;
  }
  
    // ==========================
  // HITUNG TOTAL PERALATAN
  // ==========================
  Future<int> getTotalItems() async {
    final snapshot = await _items.get();
    return snapshot.size;
  }

}
