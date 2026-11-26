import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../cuanlist_db.dart';
import '../../utils/transaksi_helper.dart';
import '../../palete/color_palet.dart';

class PilihBankWidget extends StatefulWidget {
  final void Function(String? walletId, String? walletName) onWalletSelected;

  final String? initialWalletId;
  const PilihBankWidget({
    super.key,
    required this.onWalletSelected,
    this.initialWalletId,
  });

  @override
  State<PilihBankWidget> createState() => _PilihBankWidgetState();
}

class _PilihBankWidgetState extends State<PilihBankWidget> {
  String? _selectedBankId;
  IconData? _walletIcon = Icons.account_balance_wallet;

  final _db = CuanlistDb();
  final userId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();

    _selectedBankId = widget.initialWalletId;

    // debugPrint('========== DEBUG PILIH BANK INIT ==========');
    // debugPrint('Initial Wallet ID : ${widget.initialWalletId}');
    // debugPrint('Selected Bank ID : $_selectedBankId');
  }

  @override
  void didUpdateWidget(covariant PilihBankWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialWalletId != widget.initialWalletId) {
      setState(() => _selectedBankId = widget.initialWalletId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _db.getBankStream(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Text('Gagal mengambil data bank.');
        }

        if (!snapshot.hasData) {
          return const Text('Data bank tidak tersedia.');
        }

        final bankList = snapshot.data!.docs;

        // Periksa apakah bank yang dipilih masih tersedia.
        final selectedExists = bankList.any(
          (bank) => bank.id == _selectedBankId,
        );

        final selectedId = selectedExists ? _selectedBankId : null;

        return SizedBox(
          width: double.infinity,
          child: DropdownMenu<String?>(
            key: ValueKey(selectedId),
            initialSelection: selectedId,
            expandedInsets: EdgeInsets.zero,
            leadingIcon: Icon(_walletIcon),
            trailingIcon: const Icon(Icons.keyboard_arrow_down),
            selectedTrailingIcon: const Icon(Icons.keyboard_arrow_up),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: ColorsPalet.borderUnfocuss),
              ),
            ),
            dropdownMenuEntries: [
              const DropdownMenuEntry<String?>(
                value: null,
                label: 'Semua Dompet',
                leadingIcon: Icon(Icons.account_balance_wallet),
              ),
              ...bankList.map((bank) {
                final data = bank.data();
                final type = data['type'] as String? ?? '';
                final iconDompet = TransactionHelper.getDompetIcon(type);

                return DropdownMenuEntry<String?>(
                  value: bank.id,
                  label: data['name'] as String? ?? 'Bank tanpa nama',
                  leadingIcon: Icon(iconDompet),
                );
              }),
            ],

            onSelected: (value) {
              if (value == null) {
                setState(() {
                  _selectedBankId = null;
                  _walletIcon = Icons.account_balance_wallet;
                });

                widget.onWalletSelected(null, 'Semua Dompet');

                return;
              }

              final selectedWallet = bankList
                  .where((bank) => bank.id == value)
                  .firstOrNull;

              final walletData = selectedWallet?.data();
              final walletName = walletData?['name']?.toString();
              final walletType = walletData?['type'] as String? ?? '';
              final selectedIcon = selectedWallet != null
                  ? TransactionHelper.getDompetIcon(walletType)
                  : Icons.account_balance_wallet;

              setState(() {
                _selectedBankId = value;
                _walletIcon = selectedIcon;
              });

              widget.onWalletSelected(value, walletName);
            },
          ),
        );
      },
    );
  }
}
