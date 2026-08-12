import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile_model.dart';
import '../models/watchlist_item_model.dart';

class FirestoreService {
  // Panggil "Sang pustakawan utama" (Singleton Instance)
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Porfil User
  Future<void> createUserProfile(
    String uid,
    String username,
    String email,
  ) async {
    // 1. Buat cetakan model dari tahap 1
    UserProfileModel newUser = UserProfileModel(
      uid: uid,
      username: username,
      email: email,
    );
    // Simpan ke: users -> [uid] -> set datanya pakai toMap()
    await _db.collection('users').doc(uid).set(newUser.toMap());
  }

  // Get User — jika belum ada, buat otomatis dari data Firebase Auth
  Future<UserProfileModel> getUserProfile(String uid) async {
    DocumentSnapshot docRaw = await _db.collection('users').doc(uid).get();
    
    if (!docRaw.exists) {
      // Profil belum ada di Firestore (misal: akun lama sebelum fitur ini dibuat)
      // Ambil info dari Firebase Auth sebagai fallback
      final authUser = FirebaseAuth.instance.currentUser;
      final emailFallback = authUser?.email ?? '';
      // Gunakan bagian sebelum '@' dari email sebagai username default
      final usernameFallback = emailFallback.isNotEmpty
          ? emailFallback.split('@').first
          : 'AnimeWatcher';
      
      // Buat dokumen profil baru secara otomatis
      await createUserProfile(uid, usernameFallback, emailFallback);
      
      return UserProfileModel(
        uid: uid,
        username: usernameFallback,
        email: emailFallback,
      );
    }
    
    return UserProfileModel.fromFirestore(docRaw);
  }

  // Bagian Watchlist
  Future<void> addToWatchlist(String uid, WatchlistItemModel item) async {
    // Simpan ke: users -> [uid] -> watchlist -> [malId]
    // Memakai item.malId.toString() sebagai ID Dokumen
    await _db
        .collection('users')
        .doc(uid)
        .collection('watchlist')
        .doc(item.malId.toString())
        .set(item.toMap());
  }

  Future<void> updateWatchListProgress(
    String uid,
    int malId,
    int watchedEps,
  ) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('watchlist')
        .doc(malId.toString())
        .update({'watchEps': watchedEps});
  }

  Future<void> updateWatchListStatus(
    String uid,
    int malId,
    String status,
  ) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('watchlist')
        .doc(malId.toString())
        .update({'status': status});
  }

  Future<void> deleteFromWatchlist(String uid, int malId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('watchlist')
        .doc(malId.toString())
        .delete();
  }

  // Stream
  Stream<List<WatchlistItemModel>> streamWatchList(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('watchlist')
        .orderBy('addedAt', descending: false)
        .snapshots()
        .map((snapshot) {
          // Setiap ada perubahan, CCTV mengirim tumpukan dokumen, kita bongkar dan ubah menjadi List of WatchlistItemModel
          return snapshot.docs
              .map((doc) => WatchlistItemModel.fromFirestore(doc))
              .toList();
        });
  }
}
