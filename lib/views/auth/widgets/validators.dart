final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Validasi email: wajib diisi dan format valid. Pesan dalam bahasa Indonesia.
String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) return 'Email wajib diisi';
  if (!_emailRegex.hasMatch(value.trim())) return 'Format email tidak valid';
  return null;
}
