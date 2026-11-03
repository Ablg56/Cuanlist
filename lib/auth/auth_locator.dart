import 'auth_repository.dart';
import 'fake_auth_repository.dart';

/// Instance autentikasi yang dipakai semua layar.
/// Tidak boleh membuat FakeAuthRepository sendiri di layar; pakai variabel ini.
AuthRepository authRepository = FakeAuthRepository();
