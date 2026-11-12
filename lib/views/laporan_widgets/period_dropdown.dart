import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';
import 'currency_formatter.dart';

/// Pemilih periode laporan: 12 bulan terakhir dengan bulan berjalan di atas.
/// Nilai item adalah [monthKey] (tahun*100+bulan) agar tidak bergantung pada
/// identitas objek DateTime.
class PeriodDropdown extends StatefulWidget {
  const PeriodDropdown({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  /// monthKey = tahun * 100 + bulan.
  final int selected;

  /// Dipanggil dengan monthKey bulan yang dipilih.
  final ValueChanged<int> onChanged;

  /// monthKey dari [dt].
  static int monthKey(DateTime dt) => dt.year * 100 + dt.month;

  /// DateTime (tanggal 1) dari [monthKey].
  static DateTime fromMonthKey(int key) => DateTime(key ~/ 100, key % 100, 1);

  @override
  State<PeriodDropdown> createState() => _PeriodDropdownState();
}

class _PeriodDropdownState extends State<PeriodDropdown> {
  List<int> _bulanTerakhir() {
    final now = DateTime.now();
    final hasil = <int>[];
    for (var i = 0; i < 12; i++) {
      var m = now.month - i;
      var y = now.year;
      while (m < 1) {
        m += 12;
        y -= 1;
      }
      hasil.add(y * 100 + m);
    }
    return hasil;
  }

  bool _isBulanIniKalender(int key) {
    final now = DateTime.now();
    return key == now.year * 100 + now.month;
  }

  String _label(int key) {
    final tahun = key ~/ 100;
    final bulan = key % 100;
    return _isBulanIniKalender(key)
        ? 'Bulan Ini - ${namaBulanTahun(tahun, bulan)}'
        : namaBulanTahun(tahun, bulan);
  }

  @override
  Widget build(BuildContext context) {
    final bulan = _bulanTerakhir();
    return PopupMenuButton<int>(
      initialValue: widget.selected,
      onSelected: widget.onChanged,
      itemBuilder: (_) => bulan.map((key) {
        final selected = key == widget.selected;
        return PopupMenuItem<int>(
          value: key,
          // Nonaktifkan bulan yang sudah dipilih (tidak ada yang berubah),
          // bukan bulan kalender yang selalu. Setelah pindah ke bulan lain,
          // bulan berjalan tetap bisa dipilih kembali.
          enabled: !selected,
          child: Text(
            _label(key),
            style: TextStyle(
              fontSize: 13,
              color: selected ? ColorsPalet.textPrimary : ColorsPalet.textSecondary,
            ),
          ),
        );
      }).toList(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: ColorsPalet.cardWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ColorsPalet.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: ColorsPalet.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _label(widget.selected),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ColorsPalet.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: ColorsPalet.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
