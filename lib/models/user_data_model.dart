class UserData {
  final String uid;
  final int resetHour;
  final int resetMinute;
  final int streak;
  final double lastProgress;
  final String lastResetDate;

  UserData({
    required this.uid,
    required this.resetHour,
    required this.resetMinute,
    this.streak = 0,
    this.lastProgress = 0.0,
    this.lastResetDate = '',
  });

  // Factory constructor untuk membuat objek dari data Firestore
  factory UserData.fromMap(Map<String, dynamic> map, String id) {
    return UserData(
      uid: id,
      // Menggunakan casting tipe data yang lebih aman (as int)
      resetHour: (map['resetHour'] ?? 23) as int,
      resetMinute: (map['resetMinute'] ?? 0) as int,
      streak: (map['streak'] ?? 0) as int,
      // Memastikan tipe data selalu double meskipun di DB tersimpan sebagai int
      lastProgress: (map['lastProgress'] ?? 0.0).toDouble(),
      lastResetDate: map['lastResetDate'] ?? '',
    );
  }

  // Mengubah objek menjadi map untuk disimpan ke Firestore
  Map<String, dynamic> toMap() {
    return {
      'resetHour': resetHour,
      'resetMinute': resetMinute,
      'streak': streak,
      'lastProgress': lastProgress,
      'lastResetDate': lastResetDate,
    };
  }

  // Tambahan: method copyWith agar mudah mengubah data saat state berubah
  UserData copyWith({
    int? streak,
    double? lastProgress,
    String? lastResetDate,
  }) {
    return UserData(
      uid: uid,
      resetHour: resetHour,
      resetMinute: resetMinute,
      streak: streak ?? this.streak,
      lastProgress: lastProgress ?? this.lastProgress,
      lastResetDate: lastResetDate ?? this.lastResetDate,
    );
  }
}