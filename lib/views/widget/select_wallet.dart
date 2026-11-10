import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../palete/color_palet.dart';

class PilihBankWidget extends StatefulWidget {
  final Function(String?, String?) onWalletSelected;
  const PilihBankWidget({super.key, required this.onWalletSelected});

  @override
  State<PilihBankWidget> createState() => _PilihBankWidgetState();
}

class _PilihBankWidgetState extends State<PilihBankWidget> {
  String? _selectedBankId;

  Stream<QuerySnapshot<Map<String, dynamic>>> _getBankStream() {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('wallets')
        .where('memberIds', arrayContains: userId)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _getBankStream(),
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
            leadingIcon: const Icon(Icons.account_balance),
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
                label: 'Semua Bank',
                leadingIcon: Icon(Icons.account_balance_wallet),
              ),

              ...bankList.map((bank) {
                final data = bank.data();

                return DropdownMenuEntry<String?>(
                  value: bank.id,
                  label: data['name'] ?? 'Bank tanpa nama',
                  leadingIcon: const Icon(Icons.account_balance),
                );
              }),
            ],

            onSelected: (value) {
              setState(() {
                _selectedBankId = value;
              });

              final selectedWallet = bankList
                  .where((bank) => bank.id == value)
                  .firstOrNull;

              widget.onWalletSelected(
                value,
                selectedWallet?.data()['name']?.toString(),
              );
            },
          ),
        );
      },
    );
  }
}
