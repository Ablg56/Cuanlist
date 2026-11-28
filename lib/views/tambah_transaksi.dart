import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../cuanlist_db.dart';
import '../models.dart';
import '../palete/color_palet.dart';
import '../services/notification_service.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

String _fmt(int n) =>
    n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

class TambahTransaksi extends StatefulWidget {
  final HistCuanTransaction? transaction;
  final Reminder? reminder;

  const TambahTransaksi({super.key, this.transaction, this.reminder});

  @override
  State<TambahTransaksi> createState() => _TambahTransaksiState();
}

class _TambahTransaksiState extends State<TambahTransaksi> {
  static const _quick = [50000, 100000, 250000, 500000];

  final _db = CuanlistDb();
  final _amountC = TextEditingController();
  final _noteC = TextEditingController();
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  StreamSubscription<List<Wallet>>? _walletSub;
  StreamSubscription<List<CuanCategory>>? _categorySub;
  Stream<List<CuanCategory>>? _catStream;
  bool _editCategoryInitialized = false;

  List<Wallet> _wallets = [];
  String _type = TxType.expense;
  String? _fromId; // dompet asal / sumber dana
  String? _toId; // dompet tujuan (khusus transfer)
  CuanCategory? _cat;
  int? _lastQuick;
  DateTime _date = DateTime.now();
  bool _saving = false;
  bool _submitted = false;

  Future<void> _hapusTransaksi() async {
    final tx = widget.transaction;
    if (tx == null) return;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: const Text(
          'Transaksi ini akan dihapus dan saldo dompet akan disesuaikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    final fs = FirebaseFirestore.instance;

    try {
      setState(() => _saving = true);

      await fs.runTransaction((transaction) async {
        if (tx.isTransfer) {
          final transferId = tx.transferId;

          if (transferId == null || transferId.isEmpty) {
            throw StateError('ID transfer tidak ditemukan.');
          }

          final transferRef = fs.collection('TRANSFER').doc(transferId);
          final transferSnap = await transaction.get(transferRef);

          if (!transferSnap.exists) {
            throw StateError('Transfer tidak ditemukan.');
          }

          final data = transferSnap.data()!;
          final sourceId = data['WALLET_ID_SUMBER'] as String;
          final destinationId = data['WALLET_ID_TUJUAN'] as String;
          final amount = (data['NOMINAL'] as num).toInt();

          final sourceRef = fs.collection('wallets').doc(sourceId);
          final destinationRef = fs.collection('wallets').doc(destinationId);

          // Baca kedua dompet sebelum melakukan perubahan.
          final sourceSnap = await transaction.get(sourceRef);
          final destinationSnap = await transaction.get(destinationRef);

          if (!sourceSnap.exists || !destinationSnap.exists) {
            throw StateError('Dompet transfer tidak ditemukan.');
          }

          final sourceBalance = (sourceSnap.data()!['balance'] as num).toInt();

          final destinationBalance = (destinationSnap.data()!['balance'] as num)
              .toInt();

          final newSourceBalance = sourceBalance + amount;
          final newDestinationBalance = destinationBalance - amount;

          if (newDestinationBalance < 0) {
            throw StateError(
              'Saldo dompet tujuan tidak cukup untuk membatalkan transfer.',
            );
          }

          final stamp = FieldValue.serverTimestamp();

          transaction.update(sourceRef, {
            'balance': newSourceBalance,
            'updatedAt': stamp,
          });

          transaction.update(destinationRef, {
            'balance': newDestinationBalance,
            'updatedAt': stamp,
          });

          transaction.delete(transferRef);
        } else {
          final txRef = fs.collection('TRANSAKSI').doc(tx.id);
          final walletRef = fs.collection('wallets').doc(tx.walletId);

          final txSnap = await transaction.get(txRef);
          final walletSnap = await transaction.get(walletRef);

          if (!txSnap.exists) {
            throw StateError('Transaksi tidak ditemukan.');
          }

          if (!walletSnap.exists) {
            throw StateError('Dompet tidak ditemukan.');
          }

          final data = txSnap.data()!;
          final amount = (data['NOMINAL'] as num).toInt();
          final balance = (walletSnap.data()!['balance'] as num).toInt();

          final isIncome = data['ALUR'] == 'MASUK';

          final newBalance = isIncome ? balance - amount : balance + amount;

          if (newBalance < 0) {
            throw StateError(
              'Saldo tidak cukup untuk menghapus transaksi pemasukan ini.',
            );
          }

          transaction.update(walletRef, {
            'balance': newBalance,
            'updatedAt': FieldValue.serverTimestamp(),
          });

          transaction.delete(txRef);
        }
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tx.isTransfer
                ? 'Transfer berhasil dihapus'
                : 'Transaksi berhasil dihapus',
          ),
        ),
      );

      context.pop();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void initState() {
    super.initState();

    final tx = widget.transaction;
    final reminder = widget.reminder;

    if (tx != null) {
      _amountC.text = _fmt(tx.amount);
      _noteC.text = tx.note;
      _type = tx.type;
      _date = tx.date;

      if (tx.isTransfer) {
        if (tx.direction == 'in') {
          _fromId = tx.counterWalletId;
          _toId = tx.walletId;
        } else {
          _fromId = tx.walletId;
          _toId = tx.counterWalletId;
        }
      } else {
        _fromId = tx.walletId;
      }
    } else if (reminder != null) {
      _type = TxType.expense;
      if (reminder.amount != null) _amountC.text = _fmt(reminder.amount!);
      _noteC.text = reminder.note;
      _fromId = reminder.walletId;
    }

    final uid = _uid;
    if (uid == null) return;

    _catStream = _db.watchCategories(uid, type: _type);

    final initialCategoryId = (tx != null && !tx.isTransfer)
        ? tx.categoryId
        : (tx == null ? reminder?.categoryId : null);

    if (initialCategoryId != null) {
      _categorySub = _catStream!.listen((list) {
        if (!mounted || _editCategoryInitialized) return;
        final matches = list.where((c) => c.id == initialCategoryId);
        setState(() {
          _cat = matches.isEmpty ? null : matches.first;
          _editCategoryInitialized = true;
        });
      });
    }

    // Ambil daftar dompet
    _walletSub = _db.watchWallets(uid).listen((list) {
      if (!mounted) return;
      final usable = list.where((x) => x.canWrite(uid)).toList();
      setState(() {
        _wallets = usable;
        if (_fromId == null || !usable.any((x) => x.id == _fromId)) {
          _fromId = usable.isEmpty ? null : usable.first.id;
        }
        if (_toId != null && !usable.any((x) => x.id == _toId)) _toId = null;
      });
    });
  }

  @override
  void dispose() {
    _walletSub?.cancel();
    _categorySub?.cancel();
    _amountC.dispose();
    _noteC.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ helpers
  int get _amount => int.tryParse(_amountC.text.replaceAll('.', '')) ?? 0;
  bool get _isTransfer => _type == TxType.transfer;

  Wallet? get _fromWallet => _wallets.where((e) => e.id == _fromId).firstOrNull;

  /// Nominal melebihi saldo dompet asal (pengeluaran & transfer).
  bool get _insufficient {
    if (_type == TxType.income) return false;

    final w = _fromWallet;
    if (w == null) return false;

    final old = widget.transaction;

    var available = w.balance;

    if (old != null && old.type == TxType.expense && old.walletId == _fromId) {
      available += old.amount;
    }

    if (old != null && old.isTransfer) {
      final oldSourceId = old.direction == 'in'
          ? old.counterWalletId
          : old.walletId;

      if (oldSourceId == _fromId) {
        available += old.amount;
      }
    }

    return _amount > available;
  }

  Color get _accent => switch (_type) {
    TxType.expense => const Color(0xFFE5384F),
    TxType.income => ColorsPalet.labelBg,
    _ => const Color(0xFF3B5BDB),
  };

  String get _dateLabel {
    const bln = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final now = DateTime.now();
    final diff = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(_date.year, _date.month, _date.day)).inDays;
    final prefix = diff == 0 ? 'Hari ini, ' : (diff == 1 ? 'Kemarin, ' : '');
    final hh = _date.hour.toString().padLeft(2, '0');
    final mm = _date.minute.toString().padLeft(2, '0');
    return '$prefix${_date.day} ${bln[_date.month - 1]} ${_date.year} – $hh:$mm';
  }

  IconData _walletIcon(String type) => switch (type) {
    WalletType.bank => Icons.account_balance,
    WalletType.ewallet => Icons.account_balance_wallet_outlined,
    _ => Icons.payments_outlined,
  };

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/beranda');
    }
  }

  // ------------------------------------------------------------ actions
  void _setType(String t) {
    if (t == _type) return;
    final uid = _uid;
    setState(() {
      _type = t;
      _cat = null;
      _submitted = false;
      if (t != TxType.transfer && uid != null) {
        _catStream = _db.watchCategories(uid, type: t);
      }
    });
  }

  void _addQuick(int v) {
    final text = _fmt(_amount + v);
    _amountC.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _lastQuick = v);
  }

  Future<String?> _pickWallet({String? selected, String? exclude}) {
    final list = _wallets.where((x) => x.id != exclude).toList();
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pilih Dompet',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: ColorsPalet.iconProfilBlue,
                  ),
                ),
              ),
            ),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Belum ada dompet yang bisa dipilih.'),
              ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final w in list)
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF131B2E),
                        child: Icon(
                          _walletIcon(w.type),
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        w.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('Tersedia: Rp ${_fmt(w.balance)}'),
                      trailing: w.id == selected
                          ? const Icon(
                              Icons.check_circle,
                              color: ColorsPalet.labelBg,
                            )
                          : null,
                      onTap: () => Navigator.pop(ctx, w.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    final time = t ?? TimeOfDay.fromDateTime(_date);
    setState(
      () => _date = DateTime(d.year, d.month, d.day, time.hour, time.minute),
    );
  }

  String? _validate() {
    if (_amount <= 0) return 'Nominal harus lebih dari 0';
    if (_fromId == null)
      return _isTransfer ? 'Pilih dompet asal' : 'Pilih sumber dana';
    if (_isTransfer) {
      if (_toId == null) return 'Pilih dompet tujuan';
      if (_toId == _fromId) return 'Dompet asal dan tujuan tidak boleh sama';
    } else if (_cat == null) {
      return 'Pilih kategori transaksi';
    }
    if (_insufficient) return 'Saldo tidak cukup';
    return null;
  }

  Future<String?> _simpan(String uid) async {
    final fs = FirebaseFirestore.instance;
    final amount = _amount;
    final ket = _noteC.text.trim();
    final tanggal = Timestamp.fromDate(_date);
    final masuk = _type == TxType.income;
    final transfer = _isTransfer;
    final cat = _cat;
    final fromRef = fs.collection('wallets').doc(_fromId);
    final toRef = _toId == null ? null : fs.collection('wallets').doc(_toId);

    String? createdTransactionId;

    await fs.runTransaction((t) async {
      // semua read dulu, baru write
      final from = await t.get(fromRef);
      if (!from.exists) throw StateError('Dompet tidak ditemukan');
      final fromBal = (from['balance'] as num).toInt();
      final stamp = FieldValue.serverTimestamp();

      if (transfer) {
        final to = await t.get(toRef!);
        if (!to.exists) throw StateError('Dompet tujuan tidak ditemukan');
        final toBal = (to['balance'] as num).toInt();
        if (fromBal < amount) throw InsufficientBalance(fromBal, amount);

        final tRef = fs.collection('TRANSFER').doc();
        createdTransactionId = tRef.id;
        t.update(fromRef, {'balance': fromBal - amount, 'updatedAt': stamp});
        t.update(toRef, {'balance': toBal + amount, 'updatedAt': stamp});
        t.set(tRef, {
          'TRANSFER_ID': tRef.id,
          'USER_ID': uid,
          'WALLET_ID_SUMBER': from.id,
          'WALLET_ID_TUJUAN': to.id,
          'WALLET_SUMBER_NAMA': from['name'],
          'WALLET_TUJUAN_NAMA': to['name'],
          'NOMINAL': amount,
          'TANGGAL': tanggal,
          'KETERANGAN': ket.isEmpty ? null : ket,
        });
      } else {
        final next = masuk ? fromBal + amount : fromBal - amount;
        if (next < 0) throw InsufficientBalance(fromBal, amount);

        final tRef = fs.collection('TRANSAKSI').doc();
        createdTransactionId = tRef.id;
        t.update(fromRef, {'balance': next, 'updatedAt': stamp});
        t.set(tRef, {
          'TRANSAKSI_ID': tRef.id,
          'USER_ID': uid,
          'WALLET_ID': from.id,
          'WALLET_NAMA': from['name'],
          'KATEGORI_ID': cat!.id,
          'KATEGORI_NAMA': cat.name,
          'ALUR': masuk ? 'MASUK' : 'KELUAR',
          'NOMINAL': amount,
          'TANGGAL': tanggal,
          'KETERANGAN': ket.isEmpty ? null : ket,
        });
      }
    });
    return createdTransactionId;
  }

  Future<void> _save() async {
    final uid = _uid;
    setState(() => _submitted = true);
    if (uid == null) return;

    final err = _validate();
    if (err != null) {
      _toast(err);
      return;
    }

    setState(() => _saving = true);
    try {
      final old = widget.transaction;

      if (old == null) {
        final walletId = _fromId;
        final txId = await _simpan(uid);
        if (txId != null && walletId != null) {
          await NotificationService.sendHistoryNotification(
            transactionId: txId,
            walletId: walletId,
          );
        }

        if (!mounted) return;
        _toast('Transaksi berhasil disimpan');
      } else {
        if (old.isTransfer) {
          final transferId = old.transferId;

          if (transferId == null || transferId.isEmpty) {
            throw StateError('ID transfer tidak ditemukan');
          }

          final fs = FirebaseFirestore.instance;
          final transferRef = fs.collection('TRANSFER').doc(transferId);

          final oldSourceId = old.direction == 'in'
              ? old.counterWalletId
              : old.walletId;

          final oldDestinationId = old.direction == 'in'
              ? old.walletId
              : old.counterWalletId;

          if (oldSourceId == null || oldDestinationId == null) {
            throw StateError('Data dompet transfer lama tidak lengkap');
          }

          final walletIds = {oldSourceId, oldDestinationId, _fromId!, _toId!};

          await fs.runTransaction((t) async {
            // Baca dokumen transfer lama.
            final transferDoc = await t.get(transferRef);

            if (!transferDoc.exists) {
              throw StateError('Data transfer tidak ditemukan');
            }

            final data = transferDoc.data()!;

            // Baca semua dompet yang terlibat.
            final walletRefs = {
              for (final id in walletIds) id: fs.collection('wallets').doc(id),
            };

            final walletDocs =
                <String, DocumentSnapshot<Map<String, dynamic>>>{};

            for (final entry in walletRefs.entries) {
              walletDocs[entry.key] = await t.get(entry.value);
            }

            for (final entry in walletDocs.entries) {
              if (!entry.value.exists) {
                throw StateError('Dompet ${entry.key} tidak ditemukan');
              }
            }

            final oldAmount = (data['NOMINAL'] as num).toInt();

            // Hitung perubahan saldo:
            // Kembalikan transfer lama.
            // Kemudian terapkan transfer baru.
            final changes = <String, int>{};

            void addChange(String id, int value) {
              changes[id] = (changes[id] ?? 0) + value;
            }

            addChange(oldSourceId, oldAmount);
            addChange(oldDestinationId, -oldAmount);

            addChange(_fromId!, -_amount);
            addChange(_toId!, _amount);

            final stamp = FieldValue.serverTimestamp();

            // Periksa seluruh saldo sebelum melakukan update.
            for (final entry in changes.entries) {
              final id = entry.key;
              final balance = (walletDocs[id]!['balance'] as num).toInt();
              final nextBalance = balance + entry.value;

              if (nextBalance < 0) {
                throw InsufficientBalance(balance, -entry.value);
              }
            }

            // Update saldo seluruh dompet.
            for (final entry in changes.entries) {
              final id = entry.key;
              final balance = (walletDocs[id]!['balance'] as num).toInt();

              t.update(walletRefs[id]!, {
                'balance': balance + entry.value,
                'updatedAt': stamp,
              });
            }

            // Update dokumen transfer.
            t.update(transferRef, {
              'WALLET_ID_SUMBER': _fromId,
              'WALLET_ID_TUJUAN': _toId,
              'WALLET_SUMBER_NAMA': walletDocs[_fromId]!['name'],
              'WALLET_TUJUAN_NAMA': walletDocs[_toId]!['name'],
              'NOMINAL': _amount,
              'TANGGAL': Timestamp.fromDate(_date),
              'KETERANGAN': _noteC.text.trim().isEmpty
                  ? null
                  : _noteC.text.trim(),
            });
          });
        } else {
          final fs = FirebaseFirestore.instance;
          final transactionRef = fs.collection('TRANSAKSI').doc(old.id);

          final oldWalletRef = fs.collection('wallets').doc(old.walletId);

          final newWalletRef = fs.collection('wallets').doc(_fromId!);

          await fs.runTransaction((t) async {
            final transactionDoc = await t.get(transactionRef);
            final oldWalletDoc = await t.get(oldWalletRef);

            if (!transactionDoc.exists) {
              throw StateError('Transaksi tidak ditemukan');
            }

            if (!oldWalletDoc.exists) {
              throw StateError('Dompet lama tidak ditemukan');
            }

            final sameWallet = old.walletId == _fromId;

            final newWalletDoc = sameWallet
                ? oldWalletDoc
                : await t.get(newWalletRef);

            if (!newWalletDoc.exists) {
              throw StateError('Dompet baru tidak ditemukan');
            }

            final oldBalance = (oldWalletDoc['balance'] as num).toInt();

            final newBalance = (newWalletDoc['balance'] as num).toInt();

            final oldAmount = (transactionDoc['NOMINAL'] as num).toInt();

            final isIncome = transactionDoc['ALUR'] == 'MASUK';

            final stamp = FieldValue.serverTimestamp();

            if (sameWallet) {
              final nextBalance = isIncome
                  ? oldBalance - oldAmount + _amount
                  : oldBalance + oldAmount - _amount;

              if (nextBalance < 0) {
                throw InsufficientBalance(
                  oldBalance + (isIncome ? 0 : oldAmount),
                  _amount,
                );
              }

              t.update(oldWalletRef, {
                'balance': nextBalance,
                'updatedAt': stamp,
              });
            } else {
              // Kembalikan saldo dompet lama.
              final oldNextBalance = isIncome
                  ? oldBalance - oldAmount
                  : oldBalance + oldAmount;

              // Terapkan transaksi ke dompet baru.
              final newNextBalance = isIncome
                  ? newBalance + _amount
                  : newBalance - _amount;

              if (newNextBalance < 0) {
                throw InsufficientBalance(newBalance, _amount);
              }

              if (oldNextBalance < 0) {
                throw StateError('Saldo dompet lama tidak valid');
              }

              t.update(oldWalletRef, {
                'balance': oldNextBalance,
                'updatedAt': stamp,
              });

              t.update(newWalletRef, {
                'balance': newNextBalance,
                'updatedAt': stamp,
              });
            }

            // Perbarui data transaksi.
            t.update(transactionRef, {
              'WALLET_ID': newWalletDoc.id,
              'WALLET_NAMA': newWalletDoc['name'],
              'NOMINAL': _amount,
              'TANGGAL': Timestamp.fromDate(_date),
              'KATEGORI_ID': _cat!.id,
              'KATEGORI_NAMA': _cat!.name,
              'KETERANGAN': _noteC.text.trim().isEmpty
                  ? null
                  : _noteC.text.trim(),
            });
          });
        }
        if (!mounted) return;
        _toast('Transaksi berhasil diperbarui');
      }

      _close();
    } on InsufficientBalance catch (e) {
      _toast('Saldo tidak cukup. Tersedia Rp ${_fmt(e.balance)}');
    } catch (e) {
      _toast('Gagal menyimpan: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ----------------------------------------------------------------- UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: _close),
        title: Text(
          widget.transaction == null ? 'Tambah Transaksi' : 'Edit Transaksi',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: ColorsPalet.iconProfilBlue,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: ColorsPalet.bgIconProfilBlue),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.transaction == null &&
                      widget.reminder == null) ...[
                    _typeTabs(),
                    const SizedBox(height: 16),
                  ],
                  _amountCard(),
                  const SizedBox(height: 20),
                  if (_isTransfer) ...[
                    _walletField(
                      label: 'Dari Dompet',
                      id: _fromId,
                      onTap: () async {
                        final id = await _pickWallet(selected: _fromId);
                        if (id != null) {
                          setState(() {
                            _fromId = id;
                            if (_toId == id) _toId = null;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    _walletField(
                      label: 'Ke Dompet',
                      id: _toId,
                      hasError: _submitted && _toId == null,
                      onTap: () async {
                        final id = await _pickWallet(
                          selected: _toId,
                          exclude: _fromId,
                        );
                        if (id != null) setState(() => _toId = id);
                      },
                    ),
                  ] else ...[
                    _walletField(
                      label: 'Sumber Dana / Rekening',
                      id: _fromId,
                      onTap: () async {
                        final id = await _pickWallet(selected: _fromId);
                        if (id != null) {
                          setState(() => _fromId = id);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    _categorySection(),
                  ],
                  const SizedBox(height: 20),
                  _label('Tanggal & Waktu Transaksi'),
                  const SizedBox(height: 8),
                  _dateField(),
                  const SizedBox(height: 20),
                  _label('Catatan / Keterangan'),
                  const SizedBox(height: 8),
                  _noteField(),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: ColorsPalet.bgIconProfilBlue),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.transaction != null) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: _saving ? null : _hapusTransaksi,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        label: const Text(
                          'Hapus Transaksi',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: (_saving || _insufficient) ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: ColorsPalet.labelBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_circle_outline),
                      label: Text(
                        widget.transaction == null
                            ? 'Simpan Transaksi'
                            : 'Simpan Perubahan',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String t) => Text(
    t,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Color(0xFF3D4A5C),
    ),
  );

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: ColorsPalet.bgIconProfilBlue),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A172033),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );

  Widget _typeTabs() {
    const items = [
      (TxType.expense, 'Pengeluaran'),
      (TxType.income, 'Pemasukan'),
      (TxType.transfer, 'Transfer'),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDFB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ColorsPalet.bgIconProfilBlue),
      ),
      child: Row(
        children: [
          for (final (t, label) in items)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _setType(t),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    color: _type == t ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: _type == t
                          ? _accent.withValues(alpha: 0.45)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_type == t) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: _type == t
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: _type == t
                              ? _accent
                              : ColorsPalet.iconProfilBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _amountCard() {
    final title = switch (_type) {
      TxType.expense => 'NOMINAL PENGELUARAN',
      TxType.income => 'NOMINAL PEMASUKAN',
      _ => 'NOMINAL TRANSFER',
    };
    final bad = (_submitted && _amount <= 0) || _insufficient;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                  color: ColorsPalet.textAbu,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD9DE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'IDR (Rp)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC62828),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text(
                'Rp',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF8A94A6),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _amountC,
                  keyboardType: TextInputType.number,
                  inputFormatters: [_RupiahFormatter()],
                  onChanged: (_) => setState(() => _lastQuick = null),
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: ColorsPalet.iconProfilBlue,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: '0',
                    hintStyle: TextStyle(color: Color(0xFFCBD2DE)),
                  ),
                ),
              ),
            ],
          ),
          Divider(
            height: 20,
            thickness: 1.5,
            color: bad ? ColorsPalet.error : const Color(0xFFD5D9E2),
          ),
          if (_insufficient)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 16,
                    color: ColorsPalet.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Saldo tidak cukup. Tersedia Rp ${_fmt(_fromWallet!.balance)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: ColorsPalet.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final v in _quick) ...[
                  _chip(v),
                  const SizedBox(width: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(int v) {
    final on = _lastQuick == v;
    return GestureDetector(
      onTap: () => _addQuick(v),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: on ? const Color(0xFFD3E0FB) : const Color(0xFFEAEDFF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '+Rp ${_fmt(v)}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: ColorsPalet.iconProfilBlue,
          ),
        ),
      ),
    );
  }

  Widget _walletField({
    required String label,
    required String? id,
    required VoidCallback onTap,
    bool hasError = false,
  }) {
    final w = _wallets.where((e) => e.id == id).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasError
                    ? ColorsPalet.error
                    : ColorsPalet.bgIconProfilBlue,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF131B2E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    w == null
                        ? Icons.account_balance_wallet_outlined
                        : _walletIcon(w.type),
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: w == null
                      ? const Text(
                          'Pilih dompet',
                          style: TextStyle(
                            fontSize: 15,
                            color: ColorsPalet.textAbu,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: ColorsPalet.iconProfilBlue,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Tersedia: Rp ${_fmt(w.balance)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF007A53),
                              ),
                            ),
                          ],
                        ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: ColorsPalet.textAbu,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _categorySection() {
    final missing = _submitted && _cat == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _label('Kategori Transaksi'),
            Text(
              'Wajib diisi',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: missing ? ColorsPalet.error : const Color(0xFF007A53),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        StreamBuilder<List<CuanCategory>>(
          stream: _catStream,
          builder: (context, snap) {
            if (snap.hasError) {
              return const Text('Gagal memuat kategori');
            }
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              );
            }
            final cats = snap.data!;
            if (cats.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Belum ada kategori. Tambahkan dulu di bawah.',
                  style: TextStyle(color: ColorsPalet.textAbu),
                ),
              );
            }
            return GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.1,
              children: [for (final c in cats) _catTile(c)],
            );
          },
        ),
        // const SizedBox(height: 10),
        // GestureDetector(
        //   onTap: _addCategory,
        //   child: CustomPaint(
        //     painter: const _DashedRRect(Color(0xFFC3C9D6)),
        //     child: Container(
        //       width: double.infinity,
        //       padding: const EdgeInsets.symmetric(vertical: 13),
        //       alignment: Alignment.center,
        //       child: const Row(
        //         mainAxisSize: MainAxisSize.min,
        //         children: [
        //           Icon(Icons.add, size: 18, color: Color(0xFF3D4A5C)),
        //           SizedBox(width: 4),
        //           Text(
        //             'Kategori Baru',
        //             style: TextStyle(
        //               fontSize: 14,
        //               fontWeight: FontWeight.w600,
        //               color: Color(0xFF3D4A5C),
        //             ),
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _catTile(CuanCategory c) {
    final on = _cat?.id == c.id;
    return GestureDetector(
      onTap: () => setState(() => _cat = c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: on ? _accent.withValues(alpha: 0.06) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: on ? _accent : ColorsPalet.bgIconProfilBlue,
            width: on ? 1.6 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: on
                    ? _accent.withValues(alpha: 0.15)
                    : const Color(0xFFEEF0FF),
                shape: BoxShape.circle,
              ),
              child: Icon(
                ikonDari(c.icon),
                size: 19,
                color: on ? _accent : const Color(0xFF3D4A5C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              c.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.2,
                fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                color: ColorsPalet.iconProfilBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateField() => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: _pickDate,
    child: Ink(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ColorsPalet.bgIconProfilBlue),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            size: 20,
            color: Color(0xFF3D4A5C),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _dateLabel,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ColorsPalet.iconProfilBlue,
              ),
            ),
          ),
          const Text(
            'Ubah',
            style: TextStyle(fontSize: 14, color: ColorsPalet.textAbu),
          ),
        ],
      ),
    ),
  );

  Widget _noteField() => TextField(
    controller: _noteC,
    minLines: 3,
    maxLines: 4,
    maxLength: 100, // sesuai ERD: KETERANGAN CHAR(100)
    buildCounter: (
      _, {
      required currentLength,
      required isFocused,
      maxLength,
    }) => null,
    decoration: InputDecoration(
      hintText: _isTransfer
          ? 'Contoh: Top up GoPay'
          : 'Contoh: Makan siang bersama teman',
      hintStyle: const TextStyle(color: Color(0xFF9AA3B2)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: ColorsPalet.bgIconProfilBlue),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: ColorsPalet.primaryTeal,
          width: 1.4,
        ),
      ),
    ),
  );
}

/// Format angka ribuan "125000" -> "125.000" saat mengetik.
class _RupiahFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue();
    if (digits.length > 12) digits = digits.substring(0, 12);
    final text = _fmt(int.parse(digits));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Border putus-putus untuk tombol "+ Kategori Baru".
class _DashedRRect extends CustomPainter {
  const _DashedRRect(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
