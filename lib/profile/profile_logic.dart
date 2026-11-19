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
