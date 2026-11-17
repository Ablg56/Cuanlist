// Repository halaman Beranda: gabungkan watchWallets dengan watchHistTransactions.
import 'package:cuanlist/cuanlist_db.dart';
import 'package:cuanlist/home/home_data.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';

/// Stream [HomeData] untuk halaman Beranda.
///
/// Gabungkan [CuanlistDb.watchWallets] dengan [CuanlistDb.watchHistTransactions]
/// lewat `switchMap`. Jika dompet kosong, emit [HomeData] kosong tanpa query
/// (whereIn kosong melempar error Firestore).
class HomeRepository {
  HomeRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Stream data beranda untuk pengguna yang sedang login.
  ///
  /// Mengembalikan stream error bila pengguna belum login.
  Stream<HomeData> watchHome() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream.error(
        StateError('Pengguna belum login'),
      );
    }

    final db = CuanlistDb();

    return db.watchWallets(uid).switchMap((wallets) {
      if (wallets.isEmpty) {
        return Stream.value(const HomeData(wallets: [], transactions: []));
      }

      final walletIds = wallets.map((w) => w.id).toList();

      return db.watchHistTransactions(
        walletIds: walletIds,
        limit: 1000,
      ).map((transactions) {
        return HomeData(wallets: wallets, transactions: transactions);
      });
    });
  }
}
