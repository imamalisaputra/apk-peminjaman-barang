import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UserModel?> signIn(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = result.user!.uid;

    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) {
      throw Exception("Data user tidak ditemukan di Firestore.");
    }

    return UserModel.fromMap(doc.id, doc.data()!);
  }

  Future<UserModel?> registerMahasiswa({
    required String name,
    required String email,
    required String password,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = result.user!.uid;

    await _db.collection('users').doc(uid).set({
      'name': name,
      'email': email,
      'role': 'mahasiswa',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return UserModel(
      id: uid,
      name: name,
      email: email,
      role: 'mahasiswa',
      createdAt: DateTime.now(),
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  User? get currentUser => _auth.currentUser;
}
