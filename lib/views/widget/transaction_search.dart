import 'package:flutter/material.dart';

import '../../palete/color_palet.dart';

class TransactionSearchWidget extends StatefulWidget {
  final Function(String) onSearch;
  final Function(DateTime?, DateTime?) onDateFilter;
  final bool hasDateFilter;

  const TransactionSearchWidget({
    super.key,
    required this.onSearch,
    required this.onDateFilter,
    this.hasDateFilter = false,
  });

  @override
  State<TransactionSearchWidget> createState() =>
      _TransactionSearchWidgetState();
}

class _TransactionSearchWidgetState extends State<TransactionSearchWidget> {
  final TextEditingController _searchController = TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  bool _isFocused = false;

  DateTime? _filterFrom;
  DateTime? _filterTo;

  @override
  void initState() {
    super.initState();

    _searchFocusNode.addListener(() {
      setState(() {
        _isFocused = _searchFocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<DateTime?> _selectDate(DateTime? initialDate) async {
    return showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: ColorsPalet.primaryNavy),
          ),
          child: child!,
        );
      },
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Pilih tanggal';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  void _showDateFilter() {
    DateTime? tempFrom = _filterFrom;
    DateTime? tempTo = _filterTo;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Filter Tanggal',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dateField(
                    label: 'From',
                    value: _formatDate(tempFrom),
                    onTap: () async {
                      final date = await _selectDate(tempFrom);

                      if (date != null) {
                        setDialogState(() => tempFrom = date);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  _dateField(
                    label: 'To',
                    value: _formatDate(tempTo),
                    onTap: () async {
                      final date = await _selectDate(tempTo);

                      if (date != null) {
                        setDialogState(() => tempTo = date);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _filterFrom = null;
                            _filterTo = null;
                          });

                          widget.onDateFilter(null, null);

                          Navigator.pop(dialogContext);
                        },
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorsPalet.primaryNavy,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          if (tempFrom != null &&
                              tempTo != null &&
                              tempFrom!.isAfter(tempTo!)) {
                            debugPrint('ERROR: Tanggal From melebihi To');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Tanggal From tidak boleh melebihi To',
                                ),
                              ),
                            );
                            return;
                          }

                          setState(() {
                            _filterFrom = tempFrom;
                            _filterTo = tempTo;
                          });

                          // debugPrint('========== FILTER TRANSAKSI ==========');
                          // debugPrint('Tanggal From : ${_formatDate(tempFrom)}');
                          // debugPrint('Tanggal To   : ${_formatDate(tempTo)}');
                          // debugPrint('From Raw     : $tempFrom');
                          // debugPrint('To Raw       : $tempTo');
                          // debugPrint('======================================');

                          widget.onDateFilter(tempFrom, tempTo);

                          Navigator.pop(dialogContext);
                        },
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _dateField({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: ColorsPalet.borderUnfocuss),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month,
                  size: 19,
                  color: ColorsPalet.primaryNavy,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(value, style: const TextStyle(fontSize: 13)),
                ),
                const Icon(Icons.keyboard_arrow_down),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return SizedBox(
      height: 50,
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: widget.onSearch,
        decoration: InputDecoration(
          labelText: 'Cari Transaksi...',
          prefixIcon: Icon(
            Icons.search,
            color: _isFocused
                ? ColorsPalet.primaryNavy
                : ColorsPalet.borderUnfocuss,
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    widget.onSearch('');
                    setState(() {});
                  },
                ),
              IconButton(
                icon: const Icon(Icons.tune),
                color: widget.hasDateFilter
                    ? ColorsPalet.primaryNavy
                    : _isFocused
                    ? ColorsPalet.primaryNavy
                    : Colors.grey,
                onPressed: _showDateFilter,
              ),
            ],
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildSearchBar();
  }
}
