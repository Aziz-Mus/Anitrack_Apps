import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileModel {
  // Definisikan loker identitas
  final String uid;
  final String username;
  final String email;
  final String? photoUrl; // Boleh kosong

  UserProfileModel({
    required this.uid,
    required this.username,
    required this.email,
    this.photoUrl,
  });

  // Mesin Baca Firestore -> Dart
  factory UserProfileModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return UserProfileModel(
      // uid menjadi nama dokumen itu sendiri langsung mengambil dalam snapshot tanpa ke Map
      uid: doc.id,
      username: data['username'] ?? 'UserTanpaNama',
      email: data['email'] ?? '',
      // Karena di deklarasikan String? jadi bisa langsung mengambil tanpa perlu decision
      photoUrl: data['photoUrl'],
    );
  }

  // Mesin Tulis (Dart -> Firestore)
  Map<String, dynamic> toMap() {
    return {
      // tidak menambahkan uid disini karena uid akan di generate sendiri
      'username': username,
      'email': email,
      'photoUrl': photoUrl,
    };
  }
}
