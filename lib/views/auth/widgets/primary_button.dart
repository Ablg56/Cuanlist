import 'package:flutter/material.dart';

import '../../../palete/color_palet.dart';

/// Tombol utama reusable untuk layar auth.
/// Warna buttonPrimary, lebar penuh, tinggi 46, radius 12.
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
      height: 46,
      child: ElevatedButton(
        onPressed: enabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              enabled ? ColorsPalet.buttonPrimary : ColorsPalet.border,
          foregroundColor: ColorsPalet.cardWhite,
          disabledBackgroundColor: ColorsPalet.border,
          disabledForegroundColor: ColorsPalet.textSecondary,
          elevation: enabled ? 0 : 0,
          shadowColor:
              enabled ? ColorsPalet.buttonPrimary.withValues(alpha: 0.25) : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ColorsPalet.cardWhite,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: ColorsPalet.cardWhite,
                  ),
                ],
              ),
      ),
    );
  }
}
