import '../services/notification_service.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'widget/collab_dompet.dart';
import '../cuanlist_db.dart';
import '../models.dart';
import '../palete/color_palet.dart';
import '../wallet/collab_rules.dart';

class Dompet extends StatefulWidget {
  const Dompet({super.key});

  @override
  State<Dompet> createState() => _DompetState();
}

class _DompetState extends State<Dompet> {
  final CuanlistDb _db = CuanlistDb();
  String? _uid;
  Stream<List<Wallet>>? _stream;

  String _filter = 'semua';
  late Future<List<WalletMember>>? _membersFuture;

  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    _uid = uid;
    if (uid != null) _stream = _db.watchWallets(uid);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _openForm(String uid, {Wallet? wallet}) async {
    Future<void> submit(
      String name,
      String type,
      int saldo,
      String noRek,
    ) async {
      if (wallet == null) {
        await _db.createWallet(
          uid: uid,
          name: name,
          type: type,
          initialBalance: saldo,
          accountNumber: noRek.isEmpty ? null : noRek,
        );
      } else {
        await _db.updateWallet(
          wallet.id,
          name: name,
          type: type,
          accountNumber: noRek,
        );
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        if (wallet == null) {
          return _WalletForm(uid: uid, wallet: null, onSubmit: submit);
        }
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 1.0,
          builder: (context, scrollController) {
            return _WalletForm(
              uid: uid,
              wallet: wallet,
              scrollController: scrollController,
              onSubmit: submit,
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(Wallet w) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus "${w.name}"?'),
        content: const Text(
          'Dompet beserta seluruh riwayat transaksinya akan dihapus permanen.'
          'Transfer dari/ke dompet lain tetap tercatat di dompet lawannya '
          'sebagai pemasukan (Isi Saldo) atau pengeluaran (Tarik Saldo).',
        ),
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
      await _db.deleteWallet(w.id);
      if (mounted) _toast('Dompet dihapus');
    } catch (_) {
      if (mounted) _toast('Gagal menghapus dompet');
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _uid;
    final stream = _stream;

    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      appBar: AppBar(
        backgroundColor: ColorsPalet.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: ColorsPalet.primaryNavy),
        title: const Text(
          'Akun & Rekening',
          style: TextStyle(
            color: ColorsPalet.primaryNavy,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      bottomNavigationBar: uid == null
          ? null
          : SafeArea(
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
                    onPressed: () => _openForm(uid),
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text(
                      'Tambah Rekening / Dompet Baru',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
      body: (uid == null || stream == null)
          ? const Center(child: Text('Silakan login terlebih dahulu'))
          : StreamBuilder<List<Wallet>>(
              stream: stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(child: Text('Gagal memuat dompet'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final all = snap.data!;
                // Dompet pertama (paling lama dibuat) dianggap dompet utama.
                final primaryId = all.isEmpty ? null : all.first.id;
                final shown = _filter == 'semua'
                    ? all
                    : all.where((w) => w.type == _filter).toList();

                int sum(String? type) => all
                    .where((w) => type == null || w.type == type)
                    .fold(0, (a, w) => a + w.balance);
                int count(String type) =>
                    all.where((w) => w.type == type).length;

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  children: [
                    _SummaryCard(
                      total: sum(null),
                      bank: sum(WalletType.bank),
                      ewallet: sum(WalletType.ewallet),
                      cash: sum(WalletType.cash),
                      count: all.length,
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _chip('semua', 'Semua (${all.length})'),
                          _chip(
                            WalletType.bank,
                            'Bank (${count(WalletType.bank)})',
                          ),
                          _chip(
                            WalletType.ewallet,
                            'E-Wallet (${count(WalletType.ewallet)})',
                          ),
                          _chip(
                            WalletType.cash,
                            'Tunai (${count(WalletType.cash)})',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (shown.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'Belum ada dompet di kategori ini',
                            style: TextStyle(color: ColorsPalet.textSecondary),
                          ),
                        ),
                      ),
                    for (final w in shown)
                      _WalletCard(
                        wallet: w,
                        isPrimary: w.id == primaryId,
                        canManage: w.isOwner(uid),
                        onEdit: () => _openForm(uid, wallet: w),
                        onDelete: () => _confirmDelete(w),
                        onCopy: () {
                          Clipboard.setData(
                            ClipboardData(text: w.accountNumber!),
                          );
                          _toast('Nomor disalin');
                        },
                      ),
                  ],
                );
              },
            ),
    );
  }

  Widget _chip(String value, String label) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: ColorsPalet.primaryNavy,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: selected ? Colors.white : ColorsPalet.primaryNavy,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: Color(0xFFE6E8F0)),
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }
}

// ============================================================ HELPERS
String _rp(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${v < 0 ? '-' : ''}Rp $b';
}

String _typeLabel(String t) => switch (t) {
  WalletType.bank => 'Bank',
  WalletType.ewallet => 'E-Wallet',
  _ => 'Cash',
};

IconData _typeIcon(String t) => switch (t) {
  WalletType.bank => Icons.account_balance,
  WalletType.ewallet => Icons.account_balance_wallet_outlined,
  _ => Icons.payments_outlined,
};

// ======================================================== SUMMARY CARD
class _SummaryCard extends StatelessWidget {
  final int total, bank, ewallet, cash, count;
  const _SummaryCard({
    required this.total,
    required this.bank,
    required this.ewallet,
    required this.cash,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(22),
      glowAlignment: Alignment.topRight,
      glowAlpha: 0.30,
      glowRadius: 1.1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Saldo Aktif',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            _rp(total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Terdistribusi pada $count dompet',
            style: const TextStyle(
              color: ColorsPalet.mintGreen,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withValues(alpha: 0.15), height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              _col('Bank', bank),
              _col('E-Wallet', ewallet),
              _col('Tunai', cash),
            ],
          ),
        ],
      ),
    );
  }

  Widget _col(String label, int v) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 3),
        Text(
          _rp(v),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

// ========================================================= WALLET CARD
class _WalletCard extends StatelessWidget {
  final Wallet wallet;
  final bool isPrimary, canManage;
  final VoidCallback onEdit, onDelete, onCopy;

  const _WalletCard({
    required this.wallet,
    required this.isPrimary,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final hasNumber =
        wallet.accountNumber != null && wallet.accountNumber!.isNotEmpty;
    return Container(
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
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: ColorsPalet.bgIconProfilBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _typeIcon(wallet.type),
                  color: ColorsPalet.iconProfilBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          wallet.name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: ColorsPalet.primaryNavy,
                          ),
                        ),
                        _badge(
                          _typeLabel(wallet.type),
                          ColorsPalet.bgIconProfilBlue,
                          ColorsPalet.iconProfilBlue,
                        ),
                        if (isPrimary)
                          _badge(
                            'Utama',
                            ColorsPalet.mintGreen,
                            ColorsPalet.iconProfilGreen,
                          ),
                        if (wallet.isShared)
                          _badge(
                            'Bersama',
                            ColorsPalet.bgIconProfilGreen,
                            ColorsPalet.iconProfilGreen,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (canManage)
                PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert,
                    color: ColorsPalet.textSecondary,
                  ),
                  onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Ubah')),
                    PopupMenuItem(
                      value: 'hapus',
                      child: Text(
                        'Hapus',
                        style: TextStyle(color: ColorsPalet.danger),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF0F1F6)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: hasNumber
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            wallet.type == WalletType.ewallet
                                ? 'Nomor Terhubung'
                                : 'Nomor Rekening',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: ColorsPalet.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          InkWell(
                            onTap: onCopy,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    wallet.accountNumber!,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: ColorsPalet.primaryNavy,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.copy,
                                  size: 14,
                                  color: ColorsPalet.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Saldo Tersedia',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: ColorsPalet.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _rp(wallet.balance),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: ColorsPalet.primaryNavy,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg),
    ),
  );
}

// ============================================================== FORM
class _WalletForm extends StatefulWidget {
  final Wallet? wallet; // null = tambah baru
  final String uid;
  final Future<void> Function(
    String name,
    String type,
    int saldoAwal,
    String noRek,
  )
  onSubmit;
  final ScrollController? scrollController;

  const _WalletForm({
    required this.uid,
    required this.wallet,
    required this.onSubmit,
    this.scrollController,
  });

  @override
  State<_WalletForm> createState() => _WalletFormState();
}

class _WalletFormState extends State<_WalletForm> {
  late Future<List<WalletMember>>? _membersFuture;

  @override
  void initState() {
    super.initState();
    _memberCount = widget.wallet?.memberIds.length ?? 0;

    if (widget.wallet != null) {
      _membersFuture = _db.getWalletMembers(widget.wallet!.id);
    }
  }

  final CuanlistDb _db = CuanlistDb();

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  late final TextEditingController _name = TextEditingController(
    text: widget.wallet?.name ?? '',
  );
  late final TextEditingController _noRek = TextEditingController(
    text: widget.wallet?.accountNumber ?? '',
  );
  final TextEditingController _saldo = TextEditingController();
  late String _type = widget.wallet?.type ?? WalletType.bank;
  bool _saving = false;
  String? _error;
  late bool _isCollab = widget.wallet?.isCollab ?? false;
  late int _memberCount;

  bool get _isEdit => widget.wallet != null;

  @override
  void dispose() {
    _name.dispose();
    _noRek.dispose();
    _saldo.dispose();
    super.dispose();
  }

  Future<void> _confirmRemoveMember(WalletMember member) async {
    // Owner tidak boleh dihapus.
    if (member.role == Role.owner) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Anggota?'),
        content: Text(
          'Apakah Anda yakin ingin mengeluarkan '
          '${member.user.name} dari dompet ini?',
        ),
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

    if (confirm != true) return;

    try {
      await _db.removeMember(
        walletId: widget.wallet!.id,
        ownerUid: widget.uid,
        memberUid: member.uid,
      );

      if (!mounted) return;

      setState(() {
        _membersFuture = _db.getWalletMembers(widget.wallet!.id);
      });

      _toast('Anggota berhasil dihapus');
    } catch (e) {
      if (mounted) {
        _toast('Gagal menghapus anggota: $e');
      }
    }
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama dompet wajib diisi');
      return;
    }
    final saldo =
        int.tryParse(_saldo.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final noRek = _type == WalletType.cash ? '' : _noRek.text.trim();

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSubmit(name, _type, saldo, noRek);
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

  Widget _buildMemberList() {
    return FutureBuilder<List<WalletMember>>(
      future: _membersFuture,

      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Text('Gagal mengambil daftar anggota');
        }

        final members = snapshot.data ?? [];

        if (members.length != _memberCount) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _memberCount = members.length);
          });
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Anggota Wallet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: ColorsPalet.primaryNavy,
              ),
            ),

            const SizedBox(height: 12),

            if (members.isEmpty) const Text('Belum ada anggota'),

            ...members.map((member) {
              final isOwner = member.role == Role.owner;

              return ListTile(
                contentPadding: EdgeInsets.zero,

                leading: CircleAvatar(
                  backgroundImage: member.user.photoUrl != null
                      ? NetworkImage(member.user.photoUrl!)
                      : null,
                  child: member.user.photoUrl == null
                      ? const Icon(Icons.person)
                      : null,
                ),

                title: Text(member.user.name),
                subtitle: Text(member.user.email),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: member.role == Role.owner
                            ? ColorsPalet.mintGreen
                            : member.role == Role.editor
                            ? ColorsPalet.bgIconProfilBlue
                            : ColorsPalet.bgIconProfilGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        switch (member.role) {
                          Role.owner => 'Owner',
                          Role.editor => 'Editor',
                          Role.viewer => 'Viewer',
                          _ => member.role,
                        },
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: ColorsPalet.primaryNavy,
                        ),
                      ),
                    ),

                    if (!isOwner)
                      IconButton(
                        tooltip: 'Hapus anggota',
                        onPressed: () => _confirmRemoveMember(member),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: ColorsPalet.danger,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCash = _type == WalletType.cash;
    final canDisable = CollabRules.canDisableCollaboration(
      memberCount: _memberCount,
      pendingInvitationCount: 0,
    );
    final locked = _isCollab && !canDisable;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        controller: widget.scrollController,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEdit ? 'Ubah Dompet' : 'Tambah Dompet Baru',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: ColorsPalet.primaryNavy,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama dompet',
                hintText: 'mis. BCA Tabungan, GoPay',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'Jenis',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: WalletType.bank,
                  child: Text('Rekening Bank'),
                ),
                DropdownMenuItem(
                  value: WalletType.ewallet,
                  child: Text('E-Wallet'),
                ),
                DropdownMenuItem(
                  value: WalletType.cash,
                  child: Text('Uang Tunai'),
                ),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            if (!isCash) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _noRek,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _type == WalletType.ewallet
                      ? 'Nomor terhubung (opsional)'
                      : 'Nomor rekening (opsional)',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
            if (!_isEdit) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _saldo,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Saldo awal',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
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
            if (_isEdit) ...[
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Aktifkan Colaborasi',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ColorsPalet.primaryNavy,
                  ),
                ),
                subtitle: Text(
                  locked
                      ? CollabRules.collabLockedHint()
                      : 'Undang orang lain untuk mengelola dompet',
                  style: TextStyle(
                    color: locked ? ColorsPalet.textSecondary : null,
                  ),
                ),
                trailing: Switch(
                  value: _isCollab,
                  activeColor: ColorsPalet.primaryNavy,
                  thumbColor: WidgetStateProperty.resolveWith(
                    (states) {
                      if (states.contains(WidgetState.disabled)) {
                        return ColorsPalet.textSecondary.withValues(
                          alpha: 0.5,
                        );
                      }
                      return null;
                    },
                  ),
                  trackColor: WidgetStateProperty.resolveWith(
                    (states) {
                      if (states.contains(WidgetState.disabled)) {
                        return ColorsPalet.border;
                      }
                      return null;
                    },
                  ),
                  onChanged: locked
                      ? null
                      : (value) async {
                          if (!value &&
                              !CollabRules.canDisableCollaboration(
                                memberCount: _memberCount,
                                pendingInvitationCount: 0,
                              )) {
                            if (mounted) {
                              _toast(
                                'Hapus semua anggota terlebih dahulu',
                              );
                            }
                            return;
                          }
                          setState(() {
                            _isCollab = value;
                          });
                          try {
                            await _db.updateWallet(
                              widget.wallet!.id,
                              isCollab: value,
                            );
                          } catch (e) {
                            setState(() {
                              _isCollab = !value;
                            });

                            _toast('Gagal mengubah status dompet');
                          }
                        },
                ),
              ),
              if (_isCollab) ...[
                const SizedBox(height: 12),
                ColabPage(
                  onInvite: (email, role) async {
                    final currentUser = FirebaseAuth.instance.currentUser;

                    if (currentUser == null) {
                      throw Exception('Silakan login terlebih dahulu');
                    }

                    await _db.inviteCollaborator(
                      uid: widget.uid,
                      selfEmail: currentUser.email ?? '',
                      wallet: widget.wallet!,
                      email: email,
                      role: role,
                    );

                    if (mounted) {
                      setState(() {
                        _membersFuture = _db.getWalletMembers(
                          widget.wallet!.id,
                        );
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                _buildMemberList(),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
