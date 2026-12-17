import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  static Stream<User?> get authChanges => _auth.authStateChanges();

  // Login.
  static Future<void> login({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Register.
  static Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Gagal membuat akun.');
    }

    await user.updateDisplayName(name.trim());

    await _db.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Mengirim email reset password.
  static Future<void> resetPassword(
    String email,
  ) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // Mengubah nama pengguna.
  static Future<void> updateName(String name) async {
    final user = currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    await user.updateDisplayName(name.trim());

    await _db.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'email': user.email ?? '',
    }, SetOptions(merge: true));
  }

  // Logout.
  static Future<void> logout() async {
    await _auth.signOut();
  }

  // Pesan error yang lebih mudah dipahami.
  static String errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Format email tidak valid.';

        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email atau password salah.';

        case 'email-already-in-use':
          return 'Email sudah digunakan.';

        case 'weak-password':
          return 'Password minimal 6 karakter.';

        case 'network-request-failed':
          return 'Periksa koneksi internet kamu.';

        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Coba lagi nanti.';

        case 'user-disabled':
          return 'Akun ini telah dinonaktifkan.';

        case 'operation-not-allowed':
          return 'Metode login belum diaktifkan di Firebase.';

        default:
          return error.message ?? 'Autentikasi gagal.';
      }
    }

    return error.toString();
  }
}
