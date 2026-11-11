import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuanlist/views/laporan_widgets/currency_formatter.dart';
import 'package:cuanlist/views/laporan_widgets/period_dropdown.dart';

class _DropdownHarness extends StatefulWidget {
  const _DropdownHarness({
    required this.initialSelected,
    required this.onChanged,
  });

  final int initialSelected; // monthKey = tahun*100+bulan
  final ValueChanged<int> onChanged;

  @override
  State<_DropdownHarness> createState() => _DropdownHarnessState();
}

class _DropdownHarnessState extends State<_DropdownHarness> {
  late int selected;

  @override
  void initState() {
    selected = widget.initialSelected;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return PeriodDropdown(
      selected: selected,
      onChanged: (k) {
        setState(() => selected = k);
        widget.onChanged(k);
      },
    );
  }
}

void main() {
  testWidgets(
    'bisa memilih kembali bulan berjalan setelah pindah ke bulan lain',
    (tester) async {
      final now = DateTime.now();
      final currentKey = now.year * 100 + now.month;

      // Bulan lain (bulan sebelumnya, menangani tahun baru).
      int otherKey;
      {
        var m = now.month - 1;
        var y = now.year;
        while (m < 1) {
          m += 12;
          y -= 1;
        }
        otherKey = y * 100 + m;
      }

      final currentLabel = 'Bulan Ini - ${namaBulanTahun(now.year, now.month)}';
      final otherLabel = namaBulanTahun(otherKey ~/ 100, otherKey % 100);

      int? chosen;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _DropdownHarness(
              initialSelected: currentKey,
              onChanged: (k) => chosen = k,
            ),
          ),
        ),
      );

      // Buka menu dan pilih bulan lain.
      await tester.tap(find.text(currentLabel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(otherLabel));
      await tester.pumpAndSettle();
      expect(chosen, otherKey, reason: 'bulan lain harus tersimpan');

      // Buka menu lagi (dropdown sekarang menampilkan otherLabel) lalu pilih
      // kembali bulan berjalan. Sebelum perbaikan, item ini disabled untuk
      // selamanya dan onChanged tidak terpanggil.
      await tester.tap(find.text(otherLabel));
      await tester.pumpAndSettle();
      await tester.tap(find.text(currentLabel));
      await tester.pumpAndSettle();
      expect(chosen, currentKey, reason: 'bulan berjalan harus dapat dipilih kembali');
    },
  );
}
