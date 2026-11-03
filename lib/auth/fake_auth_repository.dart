import 'auth_repository.dart';

/// Implementasi tiruan [AuthRepository] untuk pengembangan Tahap 1.
/// Tiap method menunggu 1 detik lalu sukses. Jika email berisi "gagal",
/// lempar [AuthFailure].
class FakeAuthRepository implements AuthRepository {
  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    _throwIfGagal(email);
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    _throwIfGagal(email);
  }

  @override
  Future<void> signInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    await Future.delayed(const Duration(seconds: 1));
    _throwIfGagal(email);
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  void _throwIfGagal(String email) {
    if (email.toLowerCase().contains('gagal')) {
      throw AuthFailure('Email atau password tidak valid');
    }
  }
}
