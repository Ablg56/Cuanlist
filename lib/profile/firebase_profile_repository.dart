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

    return ProfileData(
      uid: user.uid,
      email: email,
      name: name,
      status: status,
      photoUrl: photoUrl,
    );
  }

  @override
  Future<ProfileData> saveProfile({
    required String name,
    Uint8List? newAvatarBytes,
    bool removeAvatar = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const ProfileFailure('Pengguna belum login');
    }

    // Ambil profil saat ini untuk menyimpan status dan photoUrl lama.
    final existing = await loadProfile();

    // (a) Validasi nama dan gambar.
    final nameError = validateName(name);
    if (nameError != null) {
      throw ProfileFailure(nameError);
    }

    String? newPhotoUrl;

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
      } on ProfileFailure {
        rethrow;
      }
    }

    // (c) Tulis users/{uid} dengan set(merge: true).
    final updateData = <String, dynamic>{
      'name': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (removeAvatar) {
      updateData['photoUrl'] = null;
    } else if (newPhotoUrl != null) {
      updateData['photoUrl'] = newPhotoUrl;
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

    // Kembalikan ProfileData terbaru.
    return ProfileData(
      uid: user.uid,
      email: user.email ?? '',
      name: name.trim(),
      status: existing.status,
      photoUrl: removeAvatar ? null : (newPhotoUrl ?? existing.photoUrl),
    );
  }
}
