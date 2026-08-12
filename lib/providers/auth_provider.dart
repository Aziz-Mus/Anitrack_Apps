import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  // 1. Memanggil para pekerja dapur (Services)
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  // 2. Buku catatan sang manajer (State - Private)
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // 3. Jendela kaca (getter) agar UI bisa melihat isi catatan Manajer
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Constructor: Saat manajer pertama kali bekerja, cek apakah ada user yang sudah login sebelumnya
  AuthProvider() {
    _currentUser = _authService.getCurrentUser();
  }

  // FUNGSI LOGIN
  Future<void> login(String email, String password) async {
    _isLoading = true; // Catat: Sedang loading!
    _errorMessage = null; // Hapus pesan error lama
    notifyListeners(); // Teriak ke UI: "Tolong putar animasi loading"

    try {
      // Menyuruh resepsionis bekerja
      _currentUser = await _authService.login(email, password);
    } catch (e) {
      // Jika gagal, catat pesan merahnya
      // e.toString() akan mengambil teks dari throw Exception di service-mu
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      // finally = akan selalu dijalanka baik proses sukses maupun gagal
      _isLoading = false; // Catat: Loading Selesai
      notifyListeners(); // Teriak ke UI: "Berhenti putar loading, perbarui layar"
    }
  }

  // FUNGSI SIGN UP (KOORDINASI 2 SERVICE)
  Future<void> signUp(String username, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Suruh resepsionis (Auth) mendaftarkan akun baru
      _currentUser = await _authService.signUp(email, password);
      // 2. Jika sukses, segera ambil UID yang baru dibuat
      if (_currentUser != null) {
        // 3. KOORDINASI: Suruh pustakawan (Firestore) membuat profil
        await _firestoreService.createUserProfile(
          _currentUser!.uid,
          username,
          email,
        );
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // FUNGSI LOGOUT
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
      _currentUser = null;
    } catch (e) {
      _errorMessage = 'Gagal logout: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
