import 'package:flutter/material.dart';

import '../../../palete/color_palet.dart';

/// Logo aplikasi: lingkaran teal berisi ikon dompet putih.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: ColorsPalet.primaryTeal,
        shape: BoxShape.circle,
      ),
      child: const Center(
        child: Icon(
          Icons.account_balance_wallet,
          color: ColorsPalet.cardWhite,
          size: 28,
        ),
      ),
    );
  }
}
