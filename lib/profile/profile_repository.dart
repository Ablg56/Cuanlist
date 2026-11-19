// Lapisan data profil untuk halaman Kelola Profil.
import 'dart:typed_data';

/// Data profil yang dimuat dari Firestore dan Firebase Auth.
class ProfileData {
  final String uid;
  final String email;
  final String name;
  final String status;
  final String? photoUrl;
  final String? avatarPath;

  const ProfileData({
    required this.uid,
    required this.email,
    required this.name,
    required this.status,
    this.photoUrl,
    this.avatarPath,
  });
}

/// Kesalahan lapisan profil, pesan siap ditampilkan di UI.
class ProfileFailure implements Exception {
  final String message;
  const ProfileFailure(this.message);

  @override
  String toString() => 'ProfileFailure: $message';
}

/// Antarmuka lapisan data profil.
abstract class ProfileRepository {
  /// Muat profil pengguna yang sedang login.
  Future<ProfileData> loadProfile();

  /// Simpan perubahan profil: nama, status, avatar baru, atau hapus avatar.
  /// Mengembalikan [ProfileData] terbaru setelah disimpan.
  ///
  /// [oldAvatarPath] adalah path berkas lama di bucket (jika ada) yang akan
  /// dihapus setelah unggah berhasil.
  Future<ProfileData> saveProfile({
    required String name,
    required String status,
    Uint8List? newAvatarBytes,
    bool removeAvatar = false,
    String? oldAvatarPath,
    String? newAvatarPath,
  });
}
