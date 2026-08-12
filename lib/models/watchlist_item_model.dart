import 'package:cloud_firestore/cloud_firestore.dart';

// Definisikan Enum di luar class
enum WatchStatus { watching, completed, planToWatch, dropped }

class WatchlistItemModel {
  final int malId;
  final String title;
  final String imageUrl;
  final WatchStatus status;
  final DateTime addedAt;
  final int totalEpisodes;
  final int watchedEpisodes;

  WatchlistItemModel({
    required this.malId,
    required this.title,
    required this.imageUrl,
    required this.status,
    required this.addedAt,
    required this.totalEpisodes,
    required this.watchedEpisodes,
  });

  // Mesin Baca (Firestore -> Dart)
  factory WatchlistItemModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    WatchStatus stringEnum(String? statusStr) {
      if (statusStr == 'completed') return WatchStatus.completed;
      if (statusStr == 'planToWatch') return WatchStatus.planToWatch;
      if (statusStr == 'dropped') return WatchStatus.dropped;
      return WatchStatus.watching;
    }

    return WatchlistItemModel(
      malId: data['malId'] ?? 0,
      title: data['title'] ?? 'Tanpa Judul',
      imageUrl: data['imageUrl'] ?? '',
      status: stringEnum(data['status']),
      // Ubah Timestamp khas Firestore menjadi format waktu dart (DateTime)
      addedAt: (data['addedAt'] as Timestamp).toDate(),
      totalEpisodes: data['totalEps'] ?? 0,
      watchedEpisodes: data['watchEps'] ?? 0,
    );
  }

  // Mesin Tulis
  Map<String, dynamic> toMap() {
    String enumString(WatchStatus statusEnum) {
      if (statusEnum == WatchStatus.completed) return 'completed';
      if (statusEnum == WatchStatus.planToWatch) return 'planToWatch';
      if (statusEnum == WatchStatus.dropped) return 'dropped';
      return 'watching';
    }

    return {
      'malId': malId,
      'title': title,
      'imageUrl': imageUrl,
      'status': enumString(status),
      'addedAt': FieldValue.serverTimestamp(),
      'totalEps': totalEpisodes,
      'watchEps': watchedEpisodes,
    };
  }
}
