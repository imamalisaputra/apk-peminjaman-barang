import 'package:cloud_firestore/cloud_firestore.dart';

class ItemModel {
  final String id;
  final String name;
  final String type;
  final int quantity;
  final String description;
  final String? imageUrl;
  final DateTime? createdAt;

  ItemModel({
    required this.id,
    required this.name,
    required this.type,
    required this.quantity,
    required this.description,
    this.imageUrl,
    this.createdAt,
  });

  factory ItemModel.fromMap(String id, Map<String, dynamic> data) {
    return ItemModel(
      id: id,
      name: data['name'] ?? '',
      type: data['type'] ?? '',
      quantity: data['quantity'] ?? 0,
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'],
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'quantity': quantity,
      'description': description,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
