import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/borrowing_model.dart';

class BorrowingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _borrowings =
      FirebaseFirestore.instance.collection('borrowings');

  /* =====================================================
     CREATE PEMINJAMAN (MAHASISWA)
     ===================================================== */
  Future<void> createBorrowing(BorrowingModel borrowing) async {
    await _borrowings.add(borrowing.toMap());
  }

  /* =====================================================
     GET ALL BORROWINGS (ADMIN)
     ===================================================== */
  Stream<List<BorrowingModel>> getAllBorrowings() {
    return _borrowings
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return BorrowingModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  /* =====================================================
     GET BORROWINGS BY USER (MAHASISWA)
     ===================================================== */
  Stream<List<BorrowingModel>> getBorrowingsByUser(String userId) {
    return _borrowings
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return BorrowingModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  /* =====================================================
     UPDATE STATUS SAJA (ADMIN / USER)
     ===================================================== */
  Future<void> updateStatus(String borrowingId, String status) async {
    await _borrowings.doc(borrowingId).update({
      'status': status,
    });
  }

  /* =====================================================
     APPROVE PEMINJAMAN (ADMIN)
     - kurangi stok item
     - status -> approved
     ===================================================== */
  Future<void> approveBorrowing(BorrowingModel borrow) async {
    await _firestore.runTransaction((transaction) async {
      final itemRef = _firestore.collection('items').doc(borrow.itemId);
      final borrowRef = _borrowings.doc(borrow.id);

      final itemSnap = await transaction.get(itemRef);
      if (!itemSnap.exists) {
        throw Exception('Peralatan tidak ditemukan');
      }

      final itemData = itemSnap.data() as Map<String, dynamic>;
      final currentQty = (itemData['quantity'] ?? 0) as int;

      if (currentQty <= 0) {
        throw Exception('Stok peralatan habis');
      }

      transaction.update(itemRef, {
        'quantity': currentQty - 1,
      });

      transaction.update(borrowRef, {
        'status': 'approved',
      });
    });
  }

  /* =====================================================
     KEMBALIKAN BARANG (MAHASISWA)
     - tambah stok item
     - status -> returned
     ===================================================== */
  Future<void> markReturned(BorrowingModel borrow) async {
    await _firestore.runTransaction((transaction) async {
      final itemRef = _firestore.collection('items').doc(borrow.itemId);
      final borrowRef = _borrowings.doc(borrow.id);

      final itemSnap = await transaction.get(itemRef);
      if (!itemSnap.exists) {
        throw Exception('Peralatan tidak ditemukan');
      }

      final itemData = itemSnap.data() as Map<String, dynamic>;
      final currentQty = (itemData['quantity'] ?? 0) as int;

      transaction.update(itemRef, {
        'quantity': currentQty + 1,
      });

      transaction.update(borrowRef, {
        'status': 'returned',
      });
    });
  }

  /* =====================================================
     ADMIN DASHBOARD - STATISTIK PEMINJAMAN
     ===================================================== */
  Future<Map<String, int>> getBorrowingStats() async {
    final snapshot = await _borrowings.get();

    int pending = 0;
    int approved = 0;
    int returned = 0;
    int rejected = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'];

      switch (status) {
        case 'pending':
          pending++;
          break;
        case 'approved':
          approved++;
          break;
        case 'returned':
          returned++;
          break;
        case 'rejected':
          rejected++;
          break;
      }
    }

    return {
      'pending': pending,
      'approved': approved,
      'returned': returned,
      'rejected': rejected,
    };
  }
}
