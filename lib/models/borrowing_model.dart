import 'package:cloud_firestore/cloud_firestore.dart';


class BorrowingModel {
  final String id;
  final String itemId;
  final String userId;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status; // pending / approved / rejected / returned

  BorrowingModel({
    required this.id,
    required this.itemId,
    required this.userId,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
  });

  factory BorrowingModel.fromMap(String id, Map<String, dynamic> map) {
    return BorrowingModel(
      id: id,
      itemId: map['itemId'] ?? '',
      userId: map['userId'] ?? '',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'userId': userId,
      'startDate': startDate,
      'endDate': endDate,
      'reason': reason,
      'status': status,
      'createdAt': DateTime.now(),
    };
  }
}
