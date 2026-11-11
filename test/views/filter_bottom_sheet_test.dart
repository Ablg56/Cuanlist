import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/models.dart';
import 'package:cuanlist/report/report_filter.dart';
import 'package:cuanlist/views/laporan_widgets/filter_bottom_sheet.dart';

final List<Wallet> _wallets = [
  Wallet(
    id: 'w1',
    name: 'Tunai',
    type: WalletType.cash,
    balance: 0,
    ownerId: 'u1',
    members: {'u1': Role.owner},
    memberIds: ['u1'],
  ),
  Wallet(
    id: 'w2',
    name: 'Bank',
    type: WalletType.bank,
    balance: 0,
    ownerId: 'u1',
    members: {'u1': Role.owner},
    memberIds: ['u1'],
  ),
  Wallet(
    id: 'w3',
    name: 'E-wallet',
    type: WalletType.ewallet,
    balance: 0,
    ownerId: 'u1',
    members: {'u1': Role.owner},
    memberIds: ['u1'],
  ),
];

final List<CuanCategory> _categories = [
  CuanCategory(id: 'c1', name: 'Makanan', type: TxType.expense),
  CuanCategory(id: 'c2', name: 'Transport', type: TxType.expense),
  CuanCategory(id: 'c3', name: 'Gaji', type: TxType.income),
];

void main() {
  testWidgets('sheet terbuka dan menampilkan judul serta item', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await showFilterSheet(
                context: context,
                wallets: _wallets,
                categories: _categories,
                current: ReportFilter.none(),
              );
            });
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('Filter Laporan'), findsOneWidget);
    expect(find.text('Semua dompet'), findsOneWidget);
    expect(find.text('Semua kategori'), findsOneWidget);
    expect(find.text('Tunai'), findsOneWidget);
    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Gaji'), findsOneWidget);
  });

  testWidgets('menutup tanpa Terapkan -> null', (tester) async {
    ReportFilter? hasil;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              hasil = await showFilterSheet(
                context: context,
                wallets: _wallets,
                categories: _categories,
                current: ReportFilter.none(),
              );
            });
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    await tester.tap(find.text('Tunai'));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(30, 30));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(hasil, isNull);
  });
}
