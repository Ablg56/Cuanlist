import 'auth_repository.dart';
import 'firebase_auth_repository.dart';

/// Instance autentikasi yang dipakai semua layar.
/// Tidak boleh membuat FirebaseAuthRepository sendiri di layar; pakai variabel ini.
AuthRepository authRepository = FirebaseAuthRepository();
