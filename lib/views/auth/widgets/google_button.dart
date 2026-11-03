import 'package:flutter/material.dart';

import '../../../palete/color_palet.dart';

/// Tombol masuk/daftar dengan Google reusable.
/// Ikon "G" berwarna di dalam lingkaran (widget biasa) di kiri teks,
/// tanpa paket atau aset tambahan.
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
      height: 52,
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: ColorsPalet.textPrimary,
          side: BorderSide(color: ColorsPalet.border, width: 1),
          backgroundColor: ColorsPalet.cardWhite,
          disabledBackgroundColor: ColorsPalet.border,
          disabledForegroundColor: ColorsPalet.textSecondary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: ColorsPalet.primaryTeal,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    'G',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsPalet.cardWhite,
                    ),
                  ),
                ),
              ),
            const SizedBox(width: 8),
            if (!isLoading)
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.01,
                  color: ColorsPalet.textPrimary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
