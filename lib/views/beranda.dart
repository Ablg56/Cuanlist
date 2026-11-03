import 'package:flutter/material.dart';
import '../palete/color_palet.dart';

class Beranda extends StatefulWidget {
  const Beranda({super.key});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  bool saldoVisible = true;

  final List<Map<String, dynamic>> wallets = [
    {
      'name': 'BCA',
      'type': 'Utama • 8821',
      'balance': 'Rp 28.500.000',
      'icon': Icons.settings_outlined,
      'bg': ColorsPalet.bgIconProfilBlue,
      'iconColor': ColorsPalet.iconProfilGreen,
    },
    {
      'name': 'Mandiri',
      'type': 'Bisnis • 4109',
      'balance': 'Rp 14.250.000',
      'icon': Icons.credit_card_outlined,
      'bg': ColorsPalet.bgIconProfilBlue,
      'iconColor': ColorsPalet.iconProfilBlue,
    },
    {
      'name': 'Cash',
      'type': 'Tunai',
      'balance': 'Rp 2.000.000',
      'icon': Icons.account_balance_wallet_outlined,
      'bg': ColorsPalet.bgIconProfilGreen,
      'iconColor': ColorsPalet.iconProfilGreen,
    },
  ];

  final List<Map<String, dynamic>> transactions = [
    {
      'title': 'Gaji Bulanan PT Maju',
      'category': 'Rek. BCA',
      'date': 'Hari ini 09:30',
      'amount': '+Rp 15.000.000',
      'label': 'Pemasukan',
      'icon': Icons.payments_outlined,
      'income': true,
    },
    {
      'title': 'Belanja Bulanan Supermarket',
      'category': 'Makanan & Kebutuhan',
      'date': 'Kemarin',
      'amount': '-Rp 850.000',
      'label': 'BCA',
      'icon': Icons.shopping_cart_outlined,
      'income': false,
    },
    {
      'title': 'Bayar Tagihan Listrik & WiFi',
      'category': 'Utilitas',
      'date': '24 Okt',
      'amount': '-Rp 620.000',
      'label': 'Mandiri',
      'icon': Icons.bolt_outlined,
      'income': false,
    },
    {
      'title': 'Freelance UI Design Project',
      'category': 'GoPay',
      'date': '22 Okt',
      'amount': '+Rp 3.500.000',
      'label': 'Pemasukan',
      'icon': Icons.design_services_outlined,
      'income': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  backgroundColor: ColorsPalet.backgroundLight,
  body: SafeArea(
    bottom: false,
    child: SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildBalanceCard(),
          const SizedBox(height: 20),
          _buildBanner(),
          const SizedBox(height: 20),
          _buildWalletSection(),
          const SizedBox(height: 20),
          _buildTransactionSection(),
          const SizedBox(height: 25),
        ],
      ),
    ),
  ),
);
  }

  // HEADER
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9EDF2)),
        ),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: ColorsPalet.bgIconProfilBlue,
                child: Icon(
                  Icons.person,
                  color: ColorsPalet.primaryNavy,
                  size: 27,
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: ColorsPalet.mintGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo',
                  style: TextStyle(
                    fontSize: 12,
                    color: ColorsPalet.textSecondary,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Muhammad Felix',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: ColorsPalet.primaryNavy,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: ColorsPalet.primaryNavy,
              size: 25,
            ),
          ),
        ],
      ),
    );
  }

  // TOTAL SALDO
  Widget _buildBalanceCard() {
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
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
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
            Text(
              saldoVisible ? 'Rp 48.750.000' : '••••••••••',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 29,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: ColorsPalet.labelBg.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.trending_up,
                        size: 12,
                        color: ColorsPalet.mintGreen,
                      ),
                      SizedBox(width: 4),
                      Text(
                        '+14.2% bln lalu',
                        style: TextStyle(
                          color: ColorsPalet.mintGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 9),
                const Text(
                  'Arus kas stabil',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildCashflowCard(
                    title: 'Pemasukan Bulan Ini',
                    amount: '+Rp\n18.500.000',
                    subtitle: '4 Sumber masuk',
                    icon: Icons.arrow_downward_rounded,
                    isIncome: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildCashflowCard(
                    title: 'Pengeluaran Bulan Ini',
                    amount: '-Rp\n7.230.000',
                    subtitle: '21 Transaksi',
                    icon: Icons.arrow_upward_rounded,
                    isIncome: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(
              color: Colors.white.withValues(alpha: 0.12),
              height: 1,
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Text(
                  'Net Cashflow:',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
                SizedBox(width: 6),
                Text(
                  '+Rp 11.270.000',
                  style: TextStyle(
                    color: ColorsPalet.mintGreen,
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
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 10,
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
          Text(
            amount,
            style: TextStyle(
              color: accent,
              fontSize: 19,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // BANNER
  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 130,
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
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 8,
                    ),
                  ),
                  const Spacer(),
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
    );
  }

  // KANTONG & REKENING
  Widget _buildWalletSection() {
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
              const Text(
                '3 Akun Terhubung',
                style: TextStyle(
                  color: ColorsPalet.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 105,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: wallets.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final wallet = wallets[index];

              return Container(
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
                            color: wallet['bg'] as Color,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            wallet['name'] as String,
                            style: const TextStyle(
                              color: ColorsPalet.primaryNavy,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          wallet['icon'] as IconData,
                          color: wallet['iconColor'] as Color,
                          size: 19,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      wallet['type'] as String,
                      style: const TextStyle(
                        color: ColorsPalet.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      wallet['balance'] as String,
                      style: const TextStyle(
                        color: ColorsPalet.primaryNavy,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // TRANSAKSI TERBARU
  Widget _buildTransactionSection() {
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
                onPressed: () {},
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
                  for (int i = 0; i < transactions.length; i++) ...[
                    _buildTransactionItem(transactions[i]),
                    if (i != transactions.length - 1)
                      const Divider(
                        height: 1,
                        color: Color(0xFFEFF1F5),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> item) {
    final bool isIncome = item['income'] as bool;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 14,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isIncome
                  ? ColorsPalet.bgIconProfilGreen
                  : ColorsPalet.dangerBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item['icon'] as IconData,
              color: isIncome
                  ? ColorsPalet.iconProfilGreen
                  : ColorsPalet.danger,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] as String,
                  style: const TextStyle(
                    color: ColorsPalet.primaryNavy,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${item['category']}  •  ${item['date']}',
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
                item['amount'] as String,
                style: TextStyle(
                  color: isIncome
                      ? ColorsPalet.iconProfilGreen
                      : ColorsPalet.danger,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isIncome
                      ? ColorsPalet.bgIconProfilGreen
                      : ColorsPalet.bgIconProfilBlue,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  item['label'] as String,
                  style: TextStyle(
                    color: isIncome
                        ? ColorsPalet.iconProfilGreen
                        : ColorsPalet.iconProfilBlue,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}