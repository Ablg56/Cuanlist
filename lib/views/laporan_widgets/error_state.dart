import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';

/// Tampilan saat memuat laporan gagal, dengan tombol untuk mencoba kembali.
class ErrorState extends StatelessWidget {
  const ErrorState(this.pesan, this.onRetry, {super.key, this.minHeight = 240});

  final String pesan;
  final VoidCallback onRetry;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        color: ColorsPalet.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorsPalet.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 40,
            color: ColorsPalet.error,
          ),
          const SizedBox(height: 16),
          Text(
            pesan,
            style: const TextStyle(
              fontSize: 14,
              color: ColorsPalet.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: ColorsPalet.buttonPrimary,
              foregroundColor: ColorsPalet.cardWhite,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}
