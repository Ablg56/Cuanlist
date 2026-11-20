// Fungsi murni untuk profil. Tanpa dependensi Flutter dan Firebase.

/// Validasi nama lengkap.
///
/// Mengembalikan `null` bila valid, atau pesan kesalahan dalam bahasa
/// Indonesia bila tidak valid.
///
/// Aturan:
/// - wajib diisi setelah trim,
/// - minimal 2 karakter,
/// - maksimal 50 karakter.
String? validateName(String? value) {
  if (value == null) return 'Nama tidak boleh kosong';
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 'Nama tidak boleh kosong';
  if (trimmed.length < 2) return 'Nama minimal 2 karakter';
  if (trimmed.length > 50) return 'Nama maksimal 50 karakter';
  return null;
}

/// Deteksi MIME dari magic number [bytes].
///
/// Mengembalikan 'image/jpeg', 'image/png', 'image/webp', atau `null`
/// bila tidak dikenal atau terlalu pendek.
String? detectImageMime(List<int> bytes) {
  if (bytes.length < 4) return null;

  // JPEG: FF D8 FF
  if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
    return 'image/jpeg';
  }

  // PNG: 89 50 4E 47
  if (bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return 'image/png';
  }

  // WEBP: RIFF .... WEBP
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }

  return null;
}

/// Ekstensi berkas untuk [mime].
String extensionForMime(String mime) {
  switch (mime) {
    case 'image/jpeg':
      return 'jpg';
    case 'image/png':
      return 'png';
    case 'image/webp':
      return 'webp';
    default:
      return 'jpg';
  }
}

/// Apakah [bytes] merupakan gambar yang diterima: ukuran <= 1 MB dan jenis
/// yang dikenal.
bool isAcceptableImage(List<int> bytes) {
  const int maxBytes = 1024 * 1024; // 1 MB
  if (bytes.length > maxBytes) return false;
  return detectImageMime(bytes) != null;
}

/// Bangun path berkas avatar di bucket Supabase.
///
/// Format: "{uid}/{nowMillis}.{ext}"
String buildAvatarPath(String uid, int nowMillis, String ext) {
  return '$uid/$nowMillis.$ext';
}

/// Validasi status.
///
/// Mengembalikan `null` bila valid, atau pesan kesalahan dalam bahasa
/// Indonesia bila tidak valid.
///
/// Aturan:
/// - wajib diisi setelah trim,
/// - maksimal 30 karakter.
String? validateStatus(String? value) {
  if (value == null) return 'Status tidak boleh kosong';
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 'Status tidak boleh kosong';
  if (trimmed.length > 30) return 'Status maksimal 30 karakter';
  return null;
}

/// Deteksi apakah ada perubahan profil: nama berubah, status berubah,
/// ada foto baru, atau foto ditandai untuk dihapus.
bool isProfileDirty({
  required String initialName,
  required String currentName,
  required String initialStatus,
  required String currentStatus,
  required bool hasNewImage,
  required bool removeAvatarPending,
}) {
  return initialName.trim() != currentName.trim() ||
      initialStatus.trim() != currentStatus.trim() ||
      hasNewImage ||
      removeAvatarPending;
}

/// Ekstrak path avatar dari URL publik Supabase.
///
/// URL publik biasanya berbentuk:
/// https://{project}.supabase.co/storage/v1/object/public/avatars/{path}
/// Mengembalikan bagian setelah `object/public/avatars/` atau null bila
/// tidak dapat diekstrak.
String? extractAvatarPathFromUrl(String? url) {
  if (url == null || url.isEmpty) return null;
  final marker = 'object/public/avatars/';
  final idx = url.indexOf(marker);
  if (idx == -1) return null;
  return url.substring(idx + marker.length);
}

/// Status pratinjau avatar.
enum AvatarPreview { picked, existing, none }

/// Menentukan pratinjau avatar yang harus ditampilkan.
///
/// Urutan prioritas:
/// 1. picked bila ada foto yang baru dipilih ([hasPickedBytes] true).
/// 2. none bila foto ditandai dihapus ([removePhoto] true).
/// 3. existing bila masih ada foto di profil ([hasExistingPhoto] true).
/// 4. none dalam kasus lain.
AvatarPreview avatarPreview({
  required bool hasPickedBytes,
  required bool removePhoto,
  required bool hasExistingPhoto,
}) {
  if (hasPickedBytes) return AvatarPreview.picked;
  if (removePhoto) return AvatarPreview.none;
  if (hasExistingPhoto) return AvatarPreview.existing;
  return AvatarPreview.none;
}

/// Deteksi apakah ada perubahan profil yang perlu disimpan.
///
/// Mengembalikan true bila:
/// - nama ter-trim berbeda, ATAU
/// - status ter-trim berbeda, ATAU
/// - ada foto baru dipilih, ATAU
/// - foto ditandai dihapus dan masih ada foto lama.
bool hasProfileChanges({
  required String originalName,
  required String newName,
  required String originalStatus,
  required String newStatus,
  required bool hasPickedBytes,
  required bool removePhoto,
  required bool hasExistingPhoto,
}) {
  return originalName.trim() != newName.trim() ||
      originalStatus.trim() != newStatus.trim() ||
      hasPickedBytes ||
      (removePhoto && hasExistingPhoto);
}
