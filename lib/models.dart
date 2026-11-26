import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'palete/color_palet.dart';

/// Nilai konstanta yang disimpan sebagai string di Firestore.
class WalletType {
  static const cash = 'cash';
  static const bank = 'bank';
  static const ewallet = 'ewallet';
}

class TxType {
  static const income = 'income';
  static const expense = 'expense';
  static const transfer = 'transfer';
}

class Role {
  static const owner = 'owner';
  static const editor = 'editor';
  static const viewer = 'viewer';
}

class WalletMember {
  final String uid;
  final User user;
  final String role;

  WalletMember({required this.uid, required this.user, required this.role});
}

class InvitationStatus {
  static const pending = 'pending';
  static const accepted = 'accepted';
  static const rejected = 'rejected';
}

DateTime? _ts(dynamic v) => v is Timestamp ? v.toDate() : null;

// ---------------------------------------------------------------- Wallet
class Wallet {
  final String id;
  final String name;
  final String type; // WalletType
  final int balance; // rupiah utuh
  final String ownerId;
  final Map<String, String> members; // uid -> Role
  final List<String> memberIds;
  final String? accountNumber; // nomor rekening/e-wallet (string, opsional)
  final DateTime? createdAt;
  final bool? isCollab;

  const Wallet({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.ownerId,
    required this.members,
    required this.memberIds,
    this.accountNumber,
    this.createdAt,
    this.isCollab = false,
  });

  factory Wallet.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return Wallet(
      id: d.id,
      name: m['name'] as String,
      type: m['type'] as String,
      balance: (m['balance'] as num).toInt(),
      ownerId: m['ownerId'] as String,
      members: Map<String, String>.from(m['members'] ?? {}),
      memberIds: List<String>.from(m['memberIds'] ?? []),
      accountNumber: m['accountNumber'] as String?,
      createdAt: _ts(m['createdAt']),
      isCollab: m['isCollab'],
    );
  }

  String roleOf(String uid) => members[uid] ?? '';
  bool canWrite(String uid) =>
      roleOf(uid) == Role.owner || roleOf(uid) == Role.editor;
  bool isOwner(String uid) => ownerId == uid;
  bool get isShared => memberIds.length > 1;
}

class AppNotification {
  final String id;
  final DateTime? createdAt;
  final String iDDetail;
  final String isRead;
  final String type;
  final String? archiveId;
  final DateTime? readAt;

  AppNotification({
    required this.id,
    this.createdAt,
    this.readAt,
    this.archiveId,
    required this.iDDetail,
    required this.isRead,
    required this.type,
  });

  factory AppNotification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppNotification(
      id: doc.id,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      archiveId: data['archiveId'] ?? '',
      iDDetail: data['iDDetail'] ?? '',
      isRead: data['isRead'] ?? false,
      readAt: (data['readAt'] as Timestamp?)?.toDate(),
      type: data['type'] ?? '',
    );
  }
}

class User {
  final DateTime? createdAt;
  final String email;
  final String name;
  final String? photoUrl;

  User({
    this.createdAt,
    required this.email,
    required this.name,
    this.photoUrl,
  });

  factory User.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    return User(
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      photoUrl: data['photoUrl'],
    );
  }
}

// -------------------------------------------------------------- Category
class CuanCategory {
  final String id;
  final String name;
  final String type; // TxType.income | TxType.expense
  final String? icon;

  const CuanCategory({
    required this.id,
    required this.name,
    required this.type,
    this.icon,
  });

  factory CuanCategory.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return CuanCategory(
      id: d.id,
      name: m['name'] as String,
      type: m['type'] as String,
      icon: m['icon'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {'name': name, 'type': type, 'icon': icon};
}

// -------------------------------------------------------------- Reminder
/// Tagihan rutin bulanan. Disimpan di users/{uid}/reminders.
class Reminder {
  final String id;
  final String name; // mis. "Bayar kos"
  final String walletId; // dompet yang dipakai membayar
  final String? categoryId;
  final String? categoryName; // snapshot
  final int? amount; // perkiraan nominal, opsional
  final int dayOfMonth; // 1-31 (dipotong ke hari terakhir bulan bila perlu)
  final String note;
  final bool active;
  final bool? status;

  const Reminder({
    required this.id,
    required this.name,
    required this.walletId,
    required this.dayOfMonth,
    this.categoryId,
    this.categoryName,
    this.amount,
    this.note = '',
    this.active = true,
    this.status,
  });

  factory Reminder.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return Reminder(
      id: d.id,
      name: m['name'] as String,
      walletId: m['walletId'] as String,
      categoryId: m['categoryId'] as String?,
      categoryName: m['categoryName'] as String?,
      amount: (m['amount'] as num?)?.toInt(),
      dayOfMonth: (m['dayOfMonth'] as num).toInt(),
      note: (m['note'] as String?) ?? '',
      active: (m['active'] as bool?) ?? true,
      status: (m['status'] as bool?) ?? false,
    );
  }

  Reminder copyWith({
    String? name,
    String? walletId,
    String? categoryId,
    String? categoryName,
    int? amount,
    int? dayOfMonth,
    String? note,
    bool? active,
    bool? status,
  }) {
    return Reminder(
      id: id,
      name: name ?? this.name,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      amount: amount ?? this.amount,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      note: note ?? this.note,
      active: active ?? this.active,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name.trim(),
    'walletId': walletId,
    'categoryId': categoryId,
    'categoryName': categoryName,
    'amount': amount,
    'dayOfMonth': dayOfMonth,
    'note': note.trim(),
    'active': active,
    'status': status,
  };

  /// Tanggal jatuh tempo berikutnya (hari ini dihitung masih jatuh tempo).
  DateTime nextDue(DateTime now) {
    DateTime inMonth(int y, int m) {
      final last = DateTime(y, m + 1, 0).day;
      return DateTime(y, m, dayOfMonth > last ? last : dayOfMonth);
    }

    final today = DateTime(now.year, now.month, now.day);
    final thisMonth = inMonth(now.year, now.month);
    return thisMonth.isBefore(today)
        ? inMonth(now.year, now.month + 1)
        : thisMonth;
  }
}

// ----------------------------------------------------------- Transaction
class CuanTransaction {
  final String id;
  final String walletId;
  final String type; // TxType
  final int amount; // selalu positif
  final String? categoryId;
  final String? categoryName; // snapshot nama kategori saat transaksi dibuat
  final DateTime date;
  final String note;
  final String createdBy;
  final DateTime? createdAt;

  // Khusus transfer / top up
  final String? direction; // 'out' | 'in'
  final String? counterWalletId; // dompet lawan
  final String? transferId;

  const CuanTransaction({
    required this.id,
    required this.walletId,
    required this.type,
    required this.amount,
    required this.date,
    required this.createdBy,
    this.categoryId,
    this.categoryName,
    this.note = '',
    this.createdAt,
    this.direction,
    this.counterWalletId,
    this.transferId,
  });

  factory CuanTransaction.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return CuanTransaction(
      id: d.id,
      walletId: m['walletId'] as String,
      type: m['type'] as String,
      amount: (m['amount'] as num).toInt(),
      categoryId: m['categoryId'] as String?,
      categoryName: m['categoryName'] as String?,
      date: (m['date'] as Timestamp).toDate(),
      note: (m['note'] as String?) ?? '',
      createdBy: m['createdBy'] as String,
      createdAt: _ts(m['createdAt']),
      direction: m['direction'] as String?,
      counterWalletId: m['counterWalletId'] as String?,
      transferId: m['transferId'] as String?,
    );
  }

  /// Pengaruh transaksi ini terhadap saldo dompetnya (bertanda).
  int get signedAmount {
    switch (type) {
      case TxType.income:
        return amount;
      case TxType.expense:
        return -amount;
      default:
        return direction == 'in' ? amount : -amount;
    }
  }

  bool get isTransfer => type == TxType.transfer;
}

class HistCuanTransaction {
  final String id;
  final String walletId;
  final String type;
  final int amount;
  final String? categoryId;
  final String? categoryIcon;
  final String categoryName;
  final DateTime date;
  final String time;
  final String note;
  final String createdBy;
  final DateTime? createdAt;
  final String? walletName;
  final String? direction;
  final String? counterWalletId;
  final String? transferId;

  String get title => note.trim().isNotEmpty ? note : categoryName;

  String get category => categoryName;

  String get wallet => walletName ?? '-';
  const HistCuanTransaction({
    required this.id,
    required this.walletId,
    required this.time,
    required this.type,
    required this.amount,
    required this.date,
    required this.createdBy,
    this.categoryId,
    this.walletName,
    required this.categoryName,
    this.note = '',
    this.createdAt,
    this.direction,
    this.counterWalletId,
    this.transferId,
    //  this.categoryId,
    this.categoryIcon,
    // this.walletName,
  });

  factory HistCuanTransaction.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> d,
  ) {
    final m = d.data()!;
    DateTime parsedDate = DateTime.now();
    if (m['TANGGAL'] != null) {
      parsedDate = (m['TANGGAL'] as Timestamp).toDate();
    }
    ;

    return HistCuanTransaction(
      id: d.id,
      walletId: m['walletId'] as String,
      type: m['type'] as String,
      amount: (m['amount'] as num).toInt(),
      categoryId: m['categoryId'] as String?,
      categoryName: m['categoryName'] as String,
      date: (m['date'] as Timestamp).toDate(),
      time:
          "${parsedDate.hour.toString().padLeft(2, '0')}:${parsedDate.minute.toString().padLeft(2, '0')}",
      note: m['note'] as String? ?? '',
      createdBy: m['createdBy'] as String,
      createdAt: _ts(m['createdAt']),
      direction: m['direction'] as String?,
      counterWalletId: m['counterWalletId'] as String?,
      transferId: m['transferId'] as String?,
    );
  }

  int get signedAmount {
    if (type == TxType.income) return amount;
    if (type == TxType.expense) return -amount;

    if (type == TxType.transfer) {
      return direction == 'in' ? amount : -amount;
    }

    return 0;
  }

  bool get isTransfer => type == TxType.transfer;
  IconData get icon => isTransfer ? kIkonTransfer : ikonDari(categoryIcon);

  Map<String, dynamic> toHistoryMap({
    String walletName = '-',
    String? categoryIcon,
  }) {
    String alur;

    if (type == TxType.income) {
      alur = 'MASUK';
    } else if (type == TxType.expense) {
      alur = 'KELUAR';
    } else {
      alur = direction == 'in' ? 'MASUK' : 'KELUAR';
    }

    return {
      'id': id,
      'walletId': walletId,
      'WALLET_ID': walletId,
      'WALLET_NAMA': walletName,

      'ALUR': alur,
      'NOMINAL': amount,
      'TANGGAL': Timestamp.fromDate(date),

      'KATEGORI_ID': categoryId,
      'KATEGORI_ICON': categoryIcon ?? this.categoryIcon,
      'KATEGORI_NAMA': categoryName ?? (isTransfer ? 'Transfer' : 'Umum'),

      'KETERANGAN': note.isNotEmpty
          ? note
          : (isTransfer
                ? 'Transfer antar dompet'
                : categoryName ?? 'Transaksi'),

      'JENIS_TRANSAKSI': type,

      'TRANSFER_ID': transferId,
      'COUNTER_WALLET_ID': counterWalletId,
      'DIRECTION': direction,
    };
  }

  factory HistCuanTransaction.fromMap(Map<String, dynamic> m) {
    DateTime parsedDate = DateTime.now();

    if (m['date'] is Timestamp) {
      parsedDate = (m['date'] as Timestamp).toDate();
    } else if (m['TANGGAL'] is Timestamp) {
      parsedDate = (m['TANGGAL'] as Timestamp).toDate();
    }

    final jam =
        '${parsedDate.hour.toString().padLeft(2, '0')}:${parsedDate.minute.toString().padLeft(2, '0')} WIB';

    return HistCuanTransaction(
      id: m['id']?.toString() ?? '',
      walletName: m['WALLET_NAMA'],

      walletId: (m['walletId'] ?? m['WALLET_ID']).toString(),
      type: m['type']?.toString() ?? m['JENIS_TRANSAKSI']?.toString() ?? '',
      amount: ((m['amount'] ?? m['NOMINAL']) as num).toInt(),
      categoryId: (m['categoryId'] ?? m['KATEGORI_ID']) as String?,
      categoryIcon: m['KATEGORI_ICON'] as String?,
      categoryName: (m['categoryName'] ?? m['KATEGORI_NAMA']) as String,
      date: parsedDate,
      time: jam,
      note: (m['note'] ?? m['KETERANGAN'])?.toString() ?? '',
      createdBy: m['createdBy']?.toString() ?? m['USER_ID']?.toString() ?? '',
      createdAt: _ts(m['createdAt']),
      direction: m['direction']?.toString() ?? m['DIRECTION']?.toString(),
      counterWalletId:
          m['counterWalletId']?.toString() ??
          m['COUNTER_WALLET_ID']?.toString(),
      transferId: m['transferId']?.toString() ?? m['TRANSFER_ID']?.toString(),
    );
  }
}

// ------------------------------------------------------------ Invitation
class Invitation {
  final String id; // {walletId}_{email}
  final String walletId;
  final String walletName;
  final String invitedBy;
  final String inviteeEmail;
  final String role;
  final String status;

  const Invitation({
    required this.id,
    required this.walletId,
    required this.walletName,
    required this.invitedBy,
    required this.inviteeEmail,
    required this.role,
    required this.status,
  });

  factory Invitation.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return Invitation(
      id: d.id,
      walletId: m['walletId'] as String,
      walletName: m['walletName'] as String,
      invitedBy: m['invitedBy'] as String,
      inviteeEmail: m['inviteeEmail'] as String,
      role: m['role'] as String,
      status: m['status'] as String,
    );
  }
}

// ---------------------------------------------------------------- Report
class CashflowReport {
  final int income;
  final int expense;
  final Map<String, int> expenseByCategory;
  final Map<DateTime, int> netByDay;
  final List<CuanTransaction> transactions;

  const CashflowReport({
    required this.income,
    required this.expense,
    required this.expenseByCategory,
    required this.netByDay,
    required this.transactions,
  });

  int get net => income - expense;

  /// Persentase pengeluaran per kategori (0-100).
  Map<String, double> get expensePercent => {
    for (final e in expenseByCategory.entries)
      e.key: expense == 0 ? 0 : e.value * 100 / expense,
  };
}
