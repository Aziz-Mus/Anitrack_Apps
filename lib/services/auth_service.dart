import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // Mengambil alat komunikasi ke Firebase (Sang Resepsionis)
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream : Pemantau status login
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Getter : Untuk mengecek siapa user yang sedang login saat ini
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Fungsi Login (Menggunakan Future, Async, Await, dan Try-Catch)
  Future<User?> login(String email, String password) async {
    try {
      // Program akan pause karena await sampai mendapatkan hasilnya
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      // Menangkap bahasa robot Firebase dan menerjemahka
      if (e.code == 'user-not-found') {
        throw Exception('Email tidak terdaftar, silahkan buat akun');
      } else if (e.code == 'wrong-password') {
        throw Exception('Password salah, coba lagi');
      }
      throw Exception('Terjadi Kesalahan : ${e.message}');
    }
  }

  // Fungsi SignUp
  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw Exception('Email ini sudah terdaftar. Silahkan langsung login');
      } else if (e.code == 'weak-password') {
        throw Exception('Password Terlalu lemah. Gunakan minimal 8 karakter');
      } else if (e.code == 'invalid-email') {
        throw Exception('Format email tidak valid');
      }
      throw Exception('Terjadi Kesalahan : ${e.message}');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
