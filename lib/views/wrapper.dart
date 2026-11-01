import '../palete/color_palet.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Wrapper extends StatelessWidget {
  final Widget child;
  const Wrapper({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/history-transaksi')) return 1;
    if (location.startsWith('/tambah-transaksi')) return 2;
    if (location.startsWith('/laporan')) return 3;
    if (location.startsWith('/akun')) return 4;
    return 0;
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required int index,
    required String route,
  }) {
    final isSelected = _calculateSelectedIndex(context) == index;
    final color = isSelected ? ColorsPalet.primaryNavy : Colors.black54;

    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2), // Jarak antara ikon dan teks
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,

      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/tambah-transaksi'),
        backgroundColor:
            Colors.white,
        elevation: 0.0,
        shape: const CircleBorder(),
        child: Icon(
          Icons.add_circle_outlined,
          size: 60,
          color: _calculateSelectedIndex(context) == 2
              ? ColorsPalet.primaryNavy
              : Colors.black54,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        elevation: 10,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context: context,
                icon: Icons.home,
                label: 'Beranda',
                index: 0,
                route: '/beranda',
              ),

              _buildNavItem(
                context: context,
                icon: Icons.format_list_bulleted,
                label: 'Transaksi',
                index: 1,
                route: '/history-transaksi',
              ),

              const SizedBox(width: 25),

              _buildNavItem(
                context: context,
                icon: Icons.bar_chart,
                label: 'Laporan',
                index: 3,
                route: '/laporan',
              ),

              _buildNavItem(
                context: context,
                icon: Icons.person,
                label: 'Akun',
                index: 4,
                route: '/akun',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
