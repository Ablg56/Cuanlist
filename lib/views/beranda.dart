import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../services/notification_service.dart';
import '../cuanlist_db.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../home/home_data.dart';
import '../home/home_repository.dart';
import '../home/home_summary.dart';
import '../models.dart';
import '../palete/color_palet.dart';
import '../utils/transaksi_helper.dart';
import '../views/laporan_widgets/currency_formatter.dart';
import 'widget/appbar_beranda.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  final HomeRepository _homeRepo = HomeRepository();
  Stream<HomeData>? _stream;

  bool saldoVisible = true;
  @override
  void initState() {
    super.initState();

    _muatUlang();
    _initializeFCM();
  }

  Future<void> _initializeFCM() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        await NotificationService.initialize();
        await CuanlistDb().saveFCMToken(user.uid);

        debugPrint('FCM Beranda berhasil diinisialisasi');
      }
    } catch (e) {
      debugPrint('FCM initialization error: $e');
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _muatUlang() {
    setState(() {
      _stream = _homeRepo.watchHome();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      appBar: CustomAppBar(),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_stream == null)
                const Center(child: CircularProgressIndicator())
              else
                StreamBuilder<HomeData>(
                  stream: _stream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: ColorsPalet.error,
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Gagal memuat data',
                              style: TextStyle(
                                color: ColorsPalet.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              onPressed: _muatUlang,
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      );
                    }

                    final data = snapshot.data;
                    if (data == null || data.isEmpty) {
                      return _buildEmptyState();
                    }

                    return _buildContent(data);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(HomeData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBalanceCard(data),
        const SizedBox(height: 20),
        _buildBanner(),
        const SizedBox(height: 20),
        _buildWalletSection(data),
        const SizedBox(height: 20),
        _buildTransactionSection(data),
        const SizedBox(height: 25),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBalanceCard(null),
        const SizedBox(height: 20),
        _buildBanner(),
        const SizedBox(height: 20),
        _buildWalletSection(null),
        const SizedBox(height: 20),
        _buildTransactionSection(null),
        const SizedBox(height: 25),
      ],
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildBalanceCard(HomeData? data) {
    final total = data?.totalSaldo ?? 0;
    final now = DateTime.now();
    final pemasukan = data != null
        ? pemasukanBulanIni(data.transactions, now.year, now.month)
        : 0;
    final pengeluaran = data != null
        ? pengeluaranBulanIni(data.transactions, now.year, now.month)
        : 0;
    final net = pemasukan - pengeluaran;
    final adaTransaksi = data != null && data.transactions.isNotEmpty;
    final pct = persentasePertumbuhan(total, net);
    final status = labelStatus(
      pemasukan: pemasukan,
      pengeluaran: pengeluaran,
      net: net,
      adaTransaksi: adaTransaksi,
    );

    final pctText = pct != null
        ? '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(1).replaceAll('.', ',')}%'
        : '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        borderRadius: BorderRadius.circular(22),
        glowAlignment: Alignment.topRight,
        glowAlpha: 0.30,
        glowRadius: 1.1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: ColorsPalet.mintGreen,
                  size: 16,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Total Saldo Semua Akun',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      saldoVisible = !saldoVisible;
                    });
                  },
                  child: Icon(
                    saldoVisible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                saldoVisible ? formatRupiah(total) : '••••••••••',
                maxLines: 1,
                softWrap: false,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                if (pct != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ColorsPalet.labelBg.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          net >= 0 ? Icons.trending_up : Icons.trending_down,
                          size: 12,
                          color: net >= 0
                              ? ColorsPalet.mintGreen
                              : ColorsPalet.error,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$pctText bln lalu',
                          style: TextStyle(
                            color: net >= 0
                                ? ColorsPalet.mintGreen
                                : ColorsPalet.error,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (pct != null) const SizedBox(width: 9),
                if (pct != null)
                  Text(
                    status,
                    style: TextStyle(
                      color: net >= 0
                          ? ColorsPalet.mintGreen
                          : ColorsPalet.error,
                      fontSize: 11,
                    ),
                  )
                else
                  const Text(
                    'Arus kas stabil',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                Expanded(
                  child: _buildCashflowCard(
                    title: 'Pemasukan Bulan Ini',
                    amount: formatBersih(pemasukan),
                    subtitle:
                        '${jumlahKategoriPemasukanBedaBulanIni(data?.transactions ?? [], now.year, now.month)} Sumber masuk',
                    icon: Icons.arrow_downward_rounded,
                    isIncome: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildCashflowCard(
                    title: 'Pengeluaran Bulan Ini',
                    amount: formatBersih(-pengeluaran),
                    subtitle:
                        '${jumlahTransaksiKeluarBulanIni(data?.transactions ?? [], now.year, now.month)} Transaksi',
                    icon: Icons.arrow_upward_rounded,
                    isIncome: false,
                  ),
                ),
              ],
            ),
            ),
            const SizedBox(height: 16),
            Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  'Net Cashflow:',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
                SizedBox(width: 6),
                Text(
                  formatBersih(net),
                  style: TextStyle(
                    color: net >= 0 ? ColorsPalet.mintGreen : ColorsPalet.error,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashflowCard({
    required String title,
    required String amount,
    required String subtitle,
    required IconData icon,
    required bool isIncome,
  }) {
    final Color accent = isIncome
        ? ColorsPalet.mintGreen
        : const Color(0xFFFFC5C5);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white60, fontSize: 10),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 13),
              ),
            ],
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: accent,
                fontSize: 19,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BANNER
  // ==========================================

  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 130),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF006C58),
                    Color(0xFF003D3B),
                    Color(0xFF071F35),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -25,
                    top: -35,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ColorsPalet.mintGreen.withValues(alpha: 0.13),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 20,
                    bottom: -30,
                    child: Icon(
                      Icons.phone_android_rounded,
                      size: 125,
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet_outlined,
                              color: ColorsPalet.mintGreen,
                              size: 13,
                            ),
                            SizedBox(width: 5),
                            Text(
                              'Cuanlist',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Kelola Keuanganmu,\nRaih Cuanmu!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            height: 1.2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Catat pemasukan, pengeluaran, dan pantau\nkeuanganmu dengan lebih mudah.',
                          style: TextStyle(color: Colors.white70, fontSize: 8),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsPalet.mintGreen,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Mulai Transaksi Sekarang  →',
                            style: TextStyle(
                              color: ColorsPalet.primaryNavy,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // KANTONG & REKENING
  // ==========================================

  Widget _buildWalletSection(HomeData? data) {
    final wallets = data?.wallets ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Kantong & Rekening',
                  style: TextStyle(
                    color: ColorsPalet.primaryNavy,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        wallets.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: 170,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: ColorsPalet.cardWhite,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color(0xFFE6EAF0)),
                    boxShadow: [
                      BoxShadow(
                        color: ColorsPalet.primaryNavy.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Text(
                    'Belum ada kantong. Tambahkan di tab Akun.',
                    style: TextStyle(
                      color: ColorsPalet.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              )
            : SizedBox(
                height: 105,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: wallets.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final wallet = wallets[index];

                    return GestureDetector(
                      onTap: () => context.go('/akun'),
                      child: Container(
                        width: 170,
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: ColorsPalet.cardWhite,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: const Color(0xFFE6EAF0)),
                          boxShadow: [
                            BoxShadow(
                              color: ColorsPalet.primaryNavy.withValues(
                                alpha: 0.03,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _walletBgColor(wallet.type),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    wallet.name,
                                    style: const TextStyle(
                                      color: ColorsPalet.primaryNavy,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  _walletIcon(wallet.type),
                                  color: _walletIconColor(wallet.type),
                                  size: 19,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              teksKartuKantong(wallet),
                              style: const TextStyle(
                                color: ColorsPalet.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              formatRupiah(wallet.balance),
                              style: const TextStyle(
                                color: ColorsPalet.primaryNavy,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
      ],
    );
  }

  Color _walletBgColor(String type) {
    switch (type) {
      case WalletType.cash:
        return ColorsPalet.bgIconProfilGreen;
      case WalletType.bank:
        return ColorsPalet.bgIconProfilBlue;
      case WalletType.ewallet:
        return ColorsPalet.bgIconProfilGreen;
      default:
        return ColorsPalet.bgIconProfilBlue;
    }
  }

  IconData _walletIcon(String type) {
    switch (type) {
      case WalletType.cash:
        return Icons.payments_outlined;
      case WalletType.bank:
        return Icons.account_balance_outlined;
      case WalletType.ewallet:
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.account_balance_outlined;
    }
  }

  Color _walletIconColor(String type) {
    switch (type) {
      case WalletType.cash:
        return ColorsPalet.iconProfilGreen;
      case WalletType.bank:
        return ColorsPalet.iconProfilBlue;
      case WalletType.ewallet:
        return ColorsPalet.iconProfilGreen;
      default:
        return ColorsPalet.iconProfilBlue;
    }
  }

  // ==========================================
  // TRANSAKSI TERBARU
  // ==========================================

  Widget _buildTransactionSection(HomeData? data) {
    final transactions = data?.transactions ?? [];
    final recent = transaksiTerbaru(transactions);
    final now = DateTime.now();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Transaksi Terbaru',
                  style: TextStyle(
                    color: ColorsPalet.primaryNavy,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/history-transaksi'),
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    color: ColorsPalet.labelBg,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          if (recent.isEmpty)
            Container(
              decoration: BoxDecoration(
                color: ColorsPalet.cardWhite,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFFE6EAF0)),
                boxShadow: [
                  BoxShadow(
                    color: ColorsPalet.primaryNavy.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'Belum ada transaksi.',
                      style: TextStyle(
                        color: ColorsPalet.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: ColorsPalet.cardWhite,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFFE6EAF0)),
                boxShadow: [
                  BoxShadow(
                    color: ColorsPalet.primaryNavy.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Column(
                  children: [
                    for (int i = 0; i < recent.length; i++) ...[
                      _buildTransactionItem(recent[i], now),
                      if (i != recent.length - 1)
                        const Divider(height: 1, color: Color(0xFFEFF1F5)),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(HistCuanTransaction tx, DateTime now) {
    final isTransfer = tx.type == TxType.transfer;
    final isKeluar =
        tx.type == TxType.expense || (isTransfer && tx.direction == 'out');

    final nominalText = formatNominalTransaksi(tx.type, tx.amount);

    final Color amountColor = isTransfer
        ? Colors.orange.shade800
        : isKeluar
        ? ColorsPalet.danger
        : ColorsPalet.iconProfilGreen;

    final title = tx.note.trim().isNotEmpty
        ? tx.note
        : (tx.categoryName.isNotEmpty ? tx.categoryName : 'Transaksi');

    final Color iconColor = isTransfer
        ? Colors.orange.shade800
        : TransactionHelper.getIconColor(tx.type);

    final Color iconBgColor = isTransfer
        ? const Color(0xFFFFF3CD)
        : TransactionHelper.getIconBgColor(tx.type);

    final IconData iconData = isTransfer
        ? Icons.swap_horiz_rounded
        : TransactionHelper.getIcon(tx.categoryName);

    final chipLabel = isTransfer
        ? 'Transfer'
        : tx.type == TxType.income
        ? 'Pemasukan'
        : 'Pengeluaran';

    final Color chipBg = isTransfer
        ? const Color(0xFFFFF3CD)
        : tx.type == TxType.income
        ? ColorsPalet.bgIconProfilGreen
        : ColorsPalet.bgIconProfilBlue;

    final Color chipText = isTransfer
        ? const Color(0xFF9A6700)
        : tx.type == TxType.income
        ? ColorsPalet.iconProfilGreen
        : ColorsPalet.iconProfilBlue;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(iconData, color: iconColor, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: ColorsPalet.primaryNavy,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formatTanggalBeranda(tx.date, now),
                  style: const TextStyle(
                    color: ColorsPalet.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                nominalText,
                style: TextStyle(
                  color: amountColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  chipLabel,
                  style: TextStyle(color: chipText, fontSize: 9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
