import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../cuanlist_db.dart';
import '../models.dart';
import '../palete/color_palet.dart';

class Pengingat extends StatefulWidget {
  const Pengingat({super.key});

  @override
  State<Pengingat> createState() => _PengingatState();
}

class _PengingatState extends State<Pengingat> {
  final CuanlistDb _db = CuanlistDb();
  late final String _uid = FirebaseAuth.instance.currentUser!.uid;
  late final Stream<List<Reminder>> _stream = _db.watchReminders(_uid);

  Map<String, String> _walletNames = {};
  StreamSubscription<List<Wallet>>? _walletSub;

  @override
  void initState() {
    super.initState();
    _walletSub = _db.watchWallets(_uid).listen((list) {
      if (!mounted) return;
      setState(() => _walletNames = {for (final w in list) w.id: w.name});
    });
  }

  @override
  void dispose() {
    _walletSub?.cancel();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openForm({Reminder? reminder}) async {
    final wallets = await _db.watchWallets(_uid).first;
    final cats =
        await _db.watchCategories(_uid, type: TxType.expense).first;
    if (!mounted) return;

    if (wallets.isEmpty) {
      _toast('Buat dompet dulu di Akun & Rekening');
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _ReminderForm(
        reminder: reminder,
        wallets: wallets,
        categories: cats,
        onSubmit: (r) async {
          if (reminder == null) {
            await _db.addReminder(_uid, r);
          } else {
            await _db.updateReminder(_uid, r);
          }
        },
      ),
    );
  }

  Future<void> _toggle(Reminder r, bool value) async {
    try {
      await _db.updateReminder(
        _uid,
        Reminder(
          id: r.id,
          name: r.name,
          walletId: r.walletId,
          dayOfMonth: r.dayOfMonth,
          categoryId: r.categoryId,
          categoryName: r.categoryName,
          amount: r.amount,
          note: r.note,
          active: value,
        ),
      );
    } catch (_) {
      if (mounted) _toast('Gagal mengubah status pengingat');
    }
  }

  Future<void> _confirmDelete(Reminder r) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus "${r.name}"?'),
        content: const Text('Pengingat ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: ColorsPalet.danger),
            ),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await _db.deleteReminder(_uid, r.id);
      if (mounted) _toast('Pengingat dihapus');
    } catch (_) {
      if (mounted) _toast('Gagal menghapus pengingat');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      appBar: AppBar(
        backgroundColor: ColorsPalet.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: ColorsPalet.primaryNavy),
        title: const Text(
          'Pengingat Pembayaran Rutin',
          style: TextStyle(
            color: ColorsPalet.primaryNavy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorsPalet.primaryNavy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_alert_outlined),
              label: const Text(
                'Tambah Pengingat',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<Reminder>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Gagal memuat pengingat'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final now = DateTime.now();
          final list = [...snap.data!]..sort((a, b) {
              if (a.active != b.active) return a.active ? -1 : 1;
              return a.nextDue(now).compareTo(b.nextDue(now));
            });

          if (list.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Belum ada pengingat.\nTambahkan tagihan rutin seperti kos, wifi, atau listrik.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ColorsPalet.textSecondary),
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              for (final r in list)
                _ReminderCard(
                  reminder: r,
                  walletName: _walletNames[r.walletId] ?? 'Dompet dihapus',
                  nextDue: r.nextDue(now),
                  onToggle: (v) => _toggle(r, v),
                  onEdit: () => _openForm(reminder: r),
                  onDelete: () => _confirmDelete(r),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ============================================================ HELPERS
const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String _tgl(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

String _rp(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${v < 0 ? '-' : ''}Rp $b';
}

// ======================= REMINDER CARD
class _ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final String walletName;
  final DateTime nextDue;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit, onDelete;

  const _ReminderCard({
    required this.reminder,
    required this.walletName,
    required this.nextDue,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final r = reminder;
    final active = r.active;
    return Opacity(
      opacity: active ? 1 : 0.6,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE6E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: ColorsPalet.bgIconProfilBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.calendar_month_outlined,
                color: ColorsPalet.iconProfilBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.name,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: ColorsPalet.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Tiap tanggal ${r.dayOfMonth} • $walletName',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: ColorsPalet.textSecondary,
                    ),
                  ),
                  if (r.amount != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Perkiraan ${_rp(r.amount!)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: ColorsPalet.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    active
                        ? 'Jatuh tempo berikutnya: ${_tgl(nextDue)}'
                        : 'Pengingat nonaktif',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: active
                          ? ColorsPalet.iconProfilGreen
                          : ColorsPalet.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Switch(
                  value: active,
                  activeThumbColor: ColorsPalet.iconProfilGreen,
                  onChanged: onToggle,
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz,
                      color: ColorsPalet.textSecondary),
                  onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Ubah')),
                    PopupMenuItem(
                      value: 'hapus',
                      child: Text('Hapus',
                          style: TextStyle(color: ColorsPalet.danger)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ======================== FORM
class _ReminderForm extends StatefulWidget {
  final Reminder? reminder; // null = tambah baru
  final List<Wallet> wallets;
  final List<CuanCategory> categories;
  final Future<void> Function(Reminder r) onSubmit;

  const _ReminderForm({
    required this.reminder,
    required this.wallets,
    required this.categories,
    required this.onSubmit,
  });

  @override
  State<_ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<_ReminderForm> {
  late final TextEditingController _name =
      TextEditingController(text: widget.reminder?.name ?? '');
  late final TextEditingController _amount = TextEditingController(
      text: widget.reminder?.amount?.toString() ?? '');
  late final TextEditingController _note =
      TextEditingController(text: widget.reminder?.note ?? '');

  late int _day = widget.reminder?.dayOfMonth ?? 1;
  late String _walletId;
  String? _categoryId;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.reminder != null;

  @override
  void initState() {
    super.initState();
    final w = widget.reminder?.walletId;
    _walletId = widget.wallets.any((x) => x.id == w)
        ? w!
        : widget.wallets.first.id;
    final c = widget.reminder?.categoryId;
    _categoryId = widget.categories.any((x) => x.id == c) ? c : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama tagihan wajib diisi');
      return;
    }
    final digits = _amount.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = digits.isEmpty ? null : int.tryParse(digits);

    String? categoryName;
    for (final c in widget.categories) {
      if (c.id == _categoryId) categoryName = c.name;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSubmit(
        Reminder(
          id: widget.reminder?.id ?? '',
          name: name,
          walletId: _walletId,
          dayOfMonth: _day,
          categoryId: _categoryId,
          categoryName: categoryName,
          amount: amount,
          note: _note.text.trim(),
          active: widget.reminder?.active ?? true,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() {
        _saving = false;
        _error = e is ArgumentError
            ? e.message.toString()
            : 'Gagal menyimpan, coba lagi';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEdit ? 'Ubah Pengingat' : 'Tambah Pengingat',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: ColorsPalet.primaryNavy,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nama tagihan',
                hintText: 'mis. Bayar kos, Tagihan wifi',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _day,
              decoration: const InputDecoration(
                labelText: 'Tanggal jatuh tempo tiap bulan',
                border: OutlineInputBorder(),
              ),
              items: [
                for (var d = 1; d <= 31; d++)
                  DropdownMenuItem(value: d, child: Text('Tanggal $d')),
              ],
              onChanged: (v) => setState(() => _day = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _walletId,
              decoration: const InputDecoration(
                labelText: 'Dibayar dari dompet',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final w in widget.wallets)
                  DropdownMenuItem(value: w.id, child: Text(w.name)),
              ],
              onChanged: (v) => setState(() => _walletId = v!),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              value: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Kategori (opsional)',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Tanpa kategori'),
                ),
                for (final c in widget.categories)
                  DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Perkiraan nominal (opsional)',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: ColorsPalet.danger)),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorsPalet.primaryNavy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}