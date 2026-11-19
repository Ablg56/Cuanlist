// Penyimpanan avatar di Supabase Storage.
import 'package:flutter/foundation.dart';
import 'package:supabase/supabase.dart';

import 'profile_repository.dart';

/// Konfigurasi Supabase (URL dan kunci publishable).
import '../config/supabase_config.dart';

/// Mengunggah dan mengambil URL publik avatar di Supabase Storage bucket
/// "avatars".
class AvatarStorage {
  AvatarStorage({SupabaseClient? client})
      : _client = client ?? SupabaseClient(supabaseUrl, supabasePublishableKey);

  final SupabaseClient _client;

  /// Unggah [bytes] ke bucket "avatars" di [path] dengan [mime].
  /// Mengembalikan URL publik berkas yang diunggah.
  ///
  /// Melempar [ProfileFailure] bila gagal (ukuran, akses ditolak, jaringan,
  /// waktu habis). Pesan asli dicatat via debugPrint (tanpa kunci).
  Future<String> upload(Uint8List bytes, String path, String mime) async {
    try {
      await _client.storage.from('avatars').uploadBinary(
        path,
        bytes,
        fileOptions: FileOptions(contentType: mime, upsert: false),
      );
      return _client.storage.from('avatars').getPublicUrl(path);
    } on Exception catch (e) {
      debugPrint('AvatarStorage.upload gagal: $e');
      final msg = _mapError(e);
      throw ProfileFailure(msg);
    }
  }

  String _mapError(Exception e) {
    final msg = e.toString();
    if (msg.contains('size') || msg.contains('byte')) {
      return 'Ukuran terlalu besar, maksimal 1 MB';
    }
    if (msg.contains('403') || msg.contains('forbidden') || msg.contains('akses')) {
      return 'Akses ditolak ke penyimpanan';
    }
    if (msg.contains('network') || msg.contains('timeout') || msg.contains('connection')) {
      return 'Koneksi jaringan gagal, coba lagi';
    }
    return 'Gagal mengunggah foto, coba lagi';
  }

  /// Hapus berkas di [path] dari bucket "avatars" secara best-effort.
  /// Tidak melempar exception bila gagal.
  Future<void> remove(String path) async {
    try {
      final result = await _client.storage.from('avatars').remove([path]);
      if (result.isEmpty) {
        debugPrint('AvatarStorage.remove path tidak terhapus: $path');
      }
    } on Exception catch (e) {
      debugPrint('AvatarStorage.remove gagal path=$path: $e');
    }
  }
}
