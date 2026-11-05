import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../palete/color_palet.dart';
import 'google_logo_data.dart';

/// Dekode base64 sekali saja saat inisialisasi aplikasi.
final Uint8List _googleLogoBytes = base64Decode(kGoogleLogoBase64);

/// Tombol masuk/daftar dengan Google reusable.
/// Ikon "G" diganti gambar logo Google dari string base64 (widget biasa),
/// lebar penuh, tinggi 46, radius 12, isi di tengah, tanpa paket atau aset
/// tambahan. Jika gambar gagal dimuat, tampilkan huruf "G" sebagai fallback.
class GoogleButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const GoogleButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !isLoading;

    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: ColorsPalet.textPrimary,
          side: BorderSide(color: ColorsPalet.border, width: 1),
          backgroundColor: ColorsPalet.cardWhite,
          disabledBackgroundColor: ColorsPalet.border,
          disabledForegroundColor: ColorsPalet.textSecondary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ColorsPalet.textPrimary,
                ),
              )
            else
              Image.memory(
                _googleLogoBytes,
                width: 20,
                height: 20,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) =>
                    const _GoogleIconFallback(),
              ),
            const SizedBox(width: 10),
            if (!isLoading)
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ColorsPalet.textPrimary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Ikon sementara (huruf "G") digunakan jika gambar logo gagal dimuat.
class _GoogleIconFallback extends StatelessWidget {
  const _GoogleIconFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: ColorsPalet.primaryTeal,
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Text(
          'G',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: ColorsPalet.cardWhite,
          ),
        ),
      ),
    );
  }
}
