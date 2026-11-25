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
    final sembunyikanNav = GoRouterState.of(context).uri
        .toString()
        .startsWith('/tambah-transaksi');
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: child,

      floatingActionButton: sembunyikanNav
          ? null
          : FloatingActionButton(
              onPressed: () => context.go('/tambah-transaksi'),
              backgroundColor: Colors.white,
              elevation: 0.0,
              shape: const CircleBorder(),
              child: FittedBox(
                fit: BoxFit.contain,
                child: Icon(
                  Icons.add_circle_outlined,
                  color: _calculateSelectedIndex(context) == 2
                      ? ColorsPalet.primaryNavy
                      : Colors.black54,
                  size: 75,
                ),
              ),
            ),
      floatingActionButtonLocation: const _CenterDockedTetap(),

      bottomNavigationBar: sembunyikanNav
          ? null
          : BottomAppBar(
              color: Colors.white,
              shape: const CircularNotchedRectangle(),
              elevation: 10,
              shadowColor: Colors.black,
              child: SizedBox(
                height: 60,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: _buildNavItem(
                        context: context,
                        icon: _calculateSelectedIndex(context) == 0
                            ? Icons.dashboard
                            : Icons.dashboard_outlined,
                        label: 'Beranda',
                        index: 0,
                        route: '/beranda',
                      ),
                    ),

                    Expanded(
                      child: _buildNavItem(
                        context: context,
                        icon: _calculateSelectedIndex(context) == 1
                            ? Icons.receipt_long
                            : Icons.receipt_long_outlined,
                        label: 'Transaksi',
                        index: 1,
                        route: '/history-transaksi',
                      ),
                    ),
                    const SizedBox(width: 60),

                    Expanded(
                      child: _buildNavItem(
                        context: context,
                        icon: _calculateSelectedIndex(context) == 3
                            ? Icons.analytics
                            : Icons.analytics_outlined,
                        label: 'Laporan',
                        index: 3,
                        route: '/laporan',
                      ),
                    ),

                    Expanded(
                      child: _buildNavItem(
                        context: context,
                        icon: _calculateSelectedIndex(context) == 4
                            ? Icons.person
                            : Icons.person_outlined,
                        label: 'Akun',
                        index: 4,
                        route: '/akun',
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _CenterDockedTetap extends FloatingActionButtonLocation {
  const _CenterDockedTetap();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry g) {
    final x = (g.scaffoldSize.width - g.floatingActionButtonSize.width) / 2.0;
    final fabY = g.contentBottom - g.floatingActionButtonSize.height / 2.0;
    final maxY = g.scaffoldSize.height -
        g.floatingActionButtonSize.height -
        g.minViewPadding.bottom;
    return Offset(x, fabY < maxY ? fabY : maxY);
  }
}