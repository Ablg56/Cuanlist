import 'package:flutter/material.dart';

import '../../../palete/color_palet.dart';

/// Segmented control gabungan untuk tab "Masuk" dan "Daftar Akun Baru".
/// Digunakan pada halaman Login dan Register.
class AuthTabSwitcher extends StatelessWidget {
  final int activeIndex; // 0 = Masuk, 1 = Daftar Akun Baru
  final VoidCallback onSelectMasuk;
  final VoidCallback onSelectDaftar;
  final bool enabled;

  const AuthTabSwitcher({
    super.key,
    required this.activeIndex,
    required this.onSelectMasuk,
    required this.onSelectDaftar,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: ColorsPalet.tabBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorsPalet.border, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Tab(
              label: 'Masuk',
              icon: Icons.lock_outline,
              active: activeIndex == 0,
              enabled: enabled,
              onTap: onSelectMasuk,
            ),
          ),
          Expanded(
            child: _Tab(
              label: 'Daftar Akun Baru',
              icon: Icons.person_add_alt_1_outlined,
              active: activeIndex == 1,
              enabled: enabled,
              onTap: onSelectDaftar,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.icon,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? ColorsPalet.cardWhite : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: ColorsPalet.textPrimary.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active
                    ? ColorsPalet.textPrimary
                    : ColorsPalet.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active
                      ? ColorsPalet.textPrimary
                      : ColorsPalet.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
