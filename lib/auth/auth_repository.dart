/// Kesalahan autentikasi yang disampaikan ke UI untuk ditampilkan sebagai pesan.
class AuthFailure implements Exception {
  final String message;
  AuthFailure(this.message);

  @override
  String toString() => 'AuthFailure: $message';
}

/// Antarmuka autentikasi Cuanlist.
abstract class AuthRepository {
  /// Masuk dengan email dan kata sandi.
  Future<void> signIn({
    required String email,
    required String password,
  });

  /// Daftar akun baru dengan nama, email, dan kata sandi.
  Future<void> register({
    required String email,
    required String password,
    required String name,
  });

  /// Masuk dengan Google.
  Future<void> signInWithGoogle();

  /// Kirim tautan reset kata sandi ke [email].
  Future<void> sendPasswordReset({required String email});

  /// Keluar dari sesi saat ini.
  Future<void> signOut();
}
