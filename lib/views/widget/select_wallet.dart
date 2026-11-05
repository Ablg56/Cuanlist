import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';

class PilihBankWidget extends StatefulWidget {
  const PilihBankWidget({super.key});

  @override
  State<PilihBankWidget> createState() => _PilihBankWidgetState();
}

class _PilihBankWidgetState extends State<PilihBankWidget> {
  final List<String> _bankList = [
    'Bank Central Asia (BCA)',
    'Bank Mandiri',
    'Bank Rakyat Indonesia (BRI)',
    'Bank Negara Indonesia (BNI)',
    'Bank Syariah Indonesia (BSI)',
  ];

  String _selectedBank = 'Bank Rakyat Indonesia (BRI)';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: DropdownMenu<String>(
            initialSelection: _selectedBank,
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
                borderSide: BorderSide(
                  color: ColorsPalet.borderUnfocuss,
                ),
              ),
            ),
            dropdownMenuEntries: _bankList.map((bank) {
              return DropdownMenuEntry<String>(
                value: bank,
                label: bank,
                leadingIcon: const Icon(Icons.account_balance),
              );
            }).toList(),
            onSelected: (value) {
              if (value == null) return;

              setState(() {
                _selectedBank = value;
              });
            },
          ),
        ),
      ],
    );
  }
}
