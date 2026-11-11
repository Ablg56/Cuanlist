import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';

/// Tampilan saat belum ada transaksi bulan ini.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.minHeight = 240,
    this.title,
    this.supportText,
    this.actionLabel,
    this.onAction,
  });

  final double minHeight;
  final String? title;
  final String? supportText;
  final String? actionLabel;
  final VoidCallback? onAction;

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
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: ColorsPalet.backgroundLight,
              borderRadius: BorderRadius.circular(32),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 32,
              color: ColorsPalet.inflowGreen,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title ?? 'Belum ada transaksi bulan ini',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: ColorsPalet.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            supportText ?? 'Catat pemasukan atau pengeluaran untuk melihat laporan.',
            style: TextStyle(
              fontSize: 13,
              color: ColorsPalet.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: ColorsPalet.buttonPrimary,
                foregroundColor: ColorsPalet.cardWhite,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
