import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final CollectionReference _users =
      FirebaseFirestore.instance.collection('users');

  // Stream daftar mahasiswa (role == 'mahasiswa')
  Stream<List<UserModel>> getMahasiswaStream() {
    return _users
        .where('role', isEqualTo: 'mahasiswa')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs.map((doc) {
        return UserModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  Future<void> addUser(UserModel user) async {
    await _users.add(user.toMap());
  }

  Future<void> updateUser(String id, UserModel user) async {
    await _users.doc(id).update(user.toMap());
  }

  Future<void> deleteUser(String id) async {
    await _users.doc(id).delete();
  }

    // ==========================
  // HITUNG TOTAL MAHASISWA
  // ==========================
  Future<int> getTotalMahasiswa() async {
    final snapshot = await _users
        .where('role', isEqualTo: 'mahasiswa')
        .get();

    return snapshot.size;
  }

}

