// Implementasi [ProfileRepository] dengan Firebase dan Supabase Storage.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'avatar_storage.dart';
import 'profile_logic.dart';
import 'profile_repository.dart';

/// Implementasi [ProfileRepository] dengan Firebase Firestore/Auth dan
/// Supabase Storage untuk avatar.
class FirebaseProfileRepository implements ProfileRepository {
  FirebaseProfileRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
    AvatarStorage? storage,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance,
        _storage = storage ?? AvatarStorage();

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final AvatarStorage _storage;

  @override
  Future<ProfileData> loadProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const ProfileFailure('Pengguna belum login');
    }

    final doc = await _db.collection('users').doc(user.uid).get();
    final data = doc.data();

    // Rantai pembacaan sama seperti akun.dart: Firestore lalu Auth.
    String? firestoreName;
    if (data?['name'] is String && (data!['name'] as String).trim().isNotEmpty) {
      firestoreName = data['name'] as String;
    }
    final name =
        firestoreName ??
        user.displayName?.trim() ??
        user.email?.split('@').first ??
        '';

    final email = user.email ?? (data?['email'] as String?) ?? '';
    final status =
        (data?['status'] as String?)?.trim().isNotEmpty == true
            ? (data!['status'] as String).trim()
            : 'Personal';

    String? photoUrl;
    if (data?['photoUrl'] is String &&
        (data!['photoUrl'] as String).trim().isNotEmpty) {
      photoUrl = data['photoUrl'] as String;
    } else if (user.photoURL?.trim().isNotEmpty == true) {
      photoUrl = user.photoURL!.trim();
    }

    final avatarPath = data?['avatarPath'] as String?;

    return ProfileData(
      uid: user.uid,
      email: email,
      name: name,
      status: status,
      photoUrl: photoUrl,
      avatarPath: avatarPath,
    );
  }

  @override
  Future<ProfileData> saveProfile({
    required String name,
    required String status,
    Uint8List? newAvatarBytes,
    bool removeAvatar = false,
    String? oldAvatarPath,
    String? newAvatarPath,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const ProfileFailure('Pengguna belum login');
    }

    // Ambil profil saat ini untuk menyimpan status dan photoUrl lama.
    final existing = await loadProfile();

    // Tentukan oldAvatarPath: pakai avatarPath yang tersimpan, atau ekstrak
    // dari photoUrl lama bila avatarPath tidak tersedia.
    String? effectiveOldAvatarPath = oldAvatarPath;
    if (effectiveOldAvatarPath == null || effectiveOldAvatarPath.isEmpty) {
      effectiveOldAvatarPath = extractAvatarPathFromUrl(existing.photoUrl);
    }

    // (a) Validasi nama dan status.
    final nameError = validateName(name);
    if (nameError != null) {
      throw ProfileFailure(nameError);
    }

    final statusError = validateStatus(status);
    if (statusError != null) {
      throw ProfileFailure(statusError);
    }

    String? newPhotoUrl;
    String? uploadPath;

    // (b) Bila ada newAvatarBytes: unggah ke Supabase.
    if (newAvatarBytes != null) {
      final mime = detectImageMime(newAvatarBytes);
      if (mime == null || !isAcceptableImage(newAvatarBytes)) {
        throw const ProfileFailure('Format atau ukuran foto tidak valid');
      }
      final ext = extensionForMime(mime);
      final path = buildAvatarPath(
        user.uid,
        DateTime.now().millisecondsSinceEpoch,
        ext,
      );
      try {
        newPhotoUrl = await _storage.upload(newAvatarBytes, path, mime);
        uploadPath = path;
      } on ProfileFailure {
        rethrow;
      }
    }

    // (c) Tulis users/{uid} dengan set(merge: true).
    final updateData = <String, dynamic>{
      'name': name.trim(),
      'status': status.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (removeAvatar) {
      updateData['photoUrl'] = null;
      updateData['avatarPath'] = null;
    } else if (newPhotoUrl != null && uploadPath != null) {
      updateData['photoUrl'] = newPhotoUrl;
      updateData['avatarPath'] = uploadPath;
    }

    try {
      await _db.collection('users').doc(user.uid).set(updateData, SetOptions(merge: true));
    } on Exception catch (e) {
      debugPrint('FirebaseProfileRepository.saveProfile Firestore gagal: $e');
      throw ProfileFailure('Gagal menyimpan profil ke server, coba lagi');
    }

    // (d) updateDisplayName dan updatePhotoURL di Firebase Auth.
    try {
      await user.updateDisplayName(name.trim());
      if (removeAvatar) {
        await user.updatePhotoURL(null);
      } else if (newPhotoUrl != null) {
        await user.updatePhotoURL(newPhotoUrl);
      }
    } on Exception catch (e) {
      debugPrint('FirebaseProfileRepository.saveProfile Auth gagal: $e');
      throw ProfileFailure('Gagal memperbarui profil di Auth, coba lagi');
    }

    // (e) Hapus file lama di bucket secara best-effort setelah simpan sukses.
    if (effectiveOldAvatarPath != null && effectiveOldAvatarPath.isNotEmpty) {
      try {
        await _storage.remove(effectiveOldAvatarPath);
      } on Exception catch (e) {
        debugPrint('FirebaseProfileRepository.saveProfile hapus file lama gagal path=$effectiveOldAvatarPath: $e');
        // Best-effort: tidak menggagalkan simpan.
      }
    }

    // Kembalikan ProfileData terbaru.
    return ProfileData(
      uid: user.uid,
      email: user.email ?? '',
      name: name.trim(),
      status: status.trim(),
      photoUrl: removeAvatar ? null : (newPhotoUrl ?? existing.photoUrl),
      avatarPath: removeAvatar ? null : uploadPath ?? existing.avatarPath,
    );
  }
}
