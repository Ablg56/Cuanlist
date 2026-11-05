final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Validasi nama: wajib diisi.
String? validateName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Nama lengkap wajib diisi';
  return null;
}

/// Validasi email: wajib diisi dan format valid. Pesan dalam bahasa Indonesia.
String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Email wajib diisi';
  if (!_emailRegex.hasMatch(value.trim())) return 'Format email tidak valid';
  return null;
}

/// Validasi kata sandi: wajib diisi.
/// Jika [minLength] diisi, pemeriksaan panjang minimal juga dilakukan.
String? validatePassword(String? value, {int? minLength}) {
  if (value == null || value.isEmpty) return 'Kata sandi wajib diisi';
  if (minLength != null && value.length < minLength) {
    return 'Kata sandi minimal $minLength karakter';
  }
  return null;
}

/// Validasi konfirmasi kata sandi: wajib diisi dan harus sama dengan [password].
String? validateConfirmPassword(String? value, String? password) {
  if (value == null || value.isEmpty) {
    return 'Konfirmasi kata sandi wajib diisi';
  }
  if (value != password) {
    return 'Konfirmasi kata sandi tidak cocok';
  }
  return null;
}
