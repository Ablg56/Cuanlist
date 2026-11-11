import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';

/// Indikator loading di tengah kartu. [minHeight] agar tinggi tetap sehingga
/// layout tidak melompat saat berubah antar state.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.minHeight = 220});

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
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: ColorsPalet.inflowGreen,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Memuat laporan...',
            style: TextStyle(
              fontSize: 12,
              color: ColorsPalet.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
