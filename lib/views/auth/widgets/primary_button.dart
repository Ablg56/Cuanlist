import 'package:flutter/material.dart';

import '../../../palete/color_palet.dart';

/// Tombol utama reusable untuk layar auth.
/// Warna buttonPrimary, teks putih, dan tampilan nonaktif jelas berbeda.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PrimaryButton({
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
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? ColorsPalet.buttonPrimary : ColorsPalet.border,
          foregroundColor: ColorsPalet.cardWhite,
          disabledBackgroundColor: ColorsPalet.border,
          disabledForegroundColor: ColorsPalet.textSecondary,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ColorsPalet.cardWhite,
                ),
              )
            : Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.01,
                    color: ColorsPalet.cardWhite,
                  ),
                ),
              ),
      ),
    );
  }
}
