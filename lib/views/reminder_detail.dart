import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:intl/intl.dart';

import '../cuanlist_db.dart';
import '../models.dart';

class ReminderDetailPage extends StatefulWidget {
  final String reminderId;

  const ReminderDetailPage({super.key, required this.reminderId});

  @override
  State<ReminderDetailPage> createState() => _ReminderDetailPageState();
}

class _ReminderDetailPageState extends State<ReminderDetailPage> {
  final CuanlistDb _db = CuanlistDb();

  static const Color primary = Color(0xFF0E4738);
  static const Color background = Color(0xFFF5F7F8);
  static const Color secondary = Color(0xFF64716D);

  late Future<Reminder?> _reminderFuture;

  @override
  void initState() {
    super.initState();
    _loadReminder();
  }

  void _loadReminder() {
    final user = auth.FirebaseAuth.instance.currentUser;

    if (user == null) {
      _reminderFuture = Future.value(null);
      return;
    }

    _reminderFuture = _db.getReminderById(widget.reminderId);
  }

  String _formatRupiah(int? amount) {
    if (amount == null) return 'Belum ditentukan';

    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF191C1E)),
        ),
        title: const Text(
          'Detail Pengingat',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF191C1E),
          ),
        ),
      ),
      body: FutureBuilder<Reminder?>(
        future: _reminderFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          if (snapshot.hasError) {
            return _buildMessageState(
              Icons.error_outline,
              'Gagal mengambil data pengingat.',
            );
          }

          final reminder = snapshot.data;

          if (reminder == null) {
            return _buildMessageState(
              Icons.event_busy_outlined,
              'Pengingat tidak ditemukan atau sudah dihapus.',
            );
          }

          return FutureBuilder<Wallet?>(
            future: _db.getWalletById(reminder.walletId),
            builder: (context, walletSnapshot) {
              if (walletSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: primary),
                );
              }

              if (walletSnapshot.hasError) {
                return _buildMessageState(
                  Icons.error_outline,
                  'Gagal mengambil data dompet.',
                );
              }

              final wallet = walletSnapshot.data;

              return _buildContent(reminder, wallet);
            },
          );
        },
      ),
    );
  }

  Widget _buildContent(Reminder reminder, Wallet? wallet) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNominalCard(reminder),

            const SizedBox(height: 22),

            _sectionTitle('RINCIAN PENGINGAT'),

            const SizedBox(height: 10),

            _buildDetailCard(reminder, wallet),

            if (reminder.note.trim().isNotEmpty) ...[
              const SizedBox(height: 22),
              _sectionTitle('CATATAN'),
              const SizedBox(height: 10),
              _buildNoteCard(reminder),
            ],

            if (reminder.status == false) ...[
              const SizedBox(height: 24),
              _buildActions(reminder),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNominalCard(Reminder reminder) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFFF0F2F3), Color(0xFFE7FFF5)],
        ),
      ),
      child: Column(
        children: [
          const Text(
            'Pengingat Transaksi',
            style: TextStyle(fontSize: 12, color: Color(0xFF45534E)),
          ),
          Text(
            reminder.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF45534E),
            ),
          ),

          if (reminder.amount != null && reminder.amount != 0) ...[
            const SizedBox(height: 5),
            Text(
              _formatRupiah(reminder.amount),
              style: const TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.w800,
                color: Color(0xFF191C1E),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: Color(0xFF7B8581),
      ),
    );
  }

  Widget _buildDetailCard(Reminder reminder, Wallet? wallet) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _detailRow(
            Icons.receipt_long_outlined,
            'Nama Tagihan',
            reminder.name,
          ),

          if (reminder.amount != null && reminder.amount != 0)
            _detailRow(
              Icons.payments_outlined,
              'Nominal Tagihan',
              _formatRupiah(reminder.amount),
            ),

          _detailRow(
            Icons.account_balance_wallet_outlined,
            'Sumber Dana',
            wallet?.name ?? 'Wallet tidak ditemukan',
          ),

          if (reminder.categoryName != null &&
              reminder.categoryName!.trim().isNotEmpty)
            _detailRow(
              Icons.bolt_rounded,
              'Kategori',
              reminder.categoryName!,
              showDot: true,
            ),
        ],
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String label,
    String value, {
    bool showDot = false,
    bool isLast = false,
    IconData? trailingIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFEDF0F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primary, size: 19),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF59635F)),
            ),
          ),

          if (showDot) ...[
            const Icon(Icons.circle, color: primary, size: 9),
            const SizedBox(width: 6),
          ],

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF202522),
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 5),
            Icon(trailingIcon, color: secondary, size: 17),
          ],
        ],
      ),
    );
  }

  Widget _buildNoteCard(Reminder reminder) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFFF0F3F3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.format_quote_rounded,
              color: primary,
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              reminder.note.isEmpty
                  ? 'Tidak ada catatan.'
                  : '“${reminder.note}”',
              style: const TextStyle(
                fontSize: 13,
                height: 1.65,
                fontStyle: FontStyle.italic,
                color: Color(0xFF56615C),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(Reminder reminder) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _catatReminder(reminder),
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Catat'),
            style: _buttonStyle(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _lewatiReminder(reminder),
            icon: const Icon(Icons.free_cancellation_outlined, size: 17),
            label: const Text('Lewati'),
            style: _buttonStyle(),
          ),
        ),
      ],
    );
  }

  ButtonStyle _buttonStyle() {
    return OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF46514C),
      backgroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFFF0F1F1)),
      minimumSize: const Size(double.infinity, 47),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    );
  }

  Future<void> _catatReminder(Reminder reminder) async {
    final result = await context.pushNamed('edit-transaksi', extra: reminder);

    if (!mounted) return;

    if (result == true) {
      setState(() {
        _reminderFuture = _db.getReminderById(widget.reminderId);
      });
    }
  }

  Future<void> _lewatiReminder(Reminder reminder) async {
    try {
      final updatedReminder = reminder.copyWith(status: true);

      await _db.updateReminderArchive(reminder.id, updatedReminder);

      if (!mounted) return;
      setState(() {
        _reminderFuture = _db.getReminderById(widget.reminderId);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal melewati pengingat: $e')));
    }
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: const Color(0xFFEDF0F0)),
    );
  }

  Widget _buildMessageState(IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 42, color: secondary),
          const SizedBox(height: 12),
          Text(message),
        ],
      ),
    );
  }
}
