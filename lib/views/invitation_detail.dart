import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../cuanlist_db.dart';

class InvitationDetailView extends StatefulWidget {
  final String? walletId;
  final String? invitationId;

  const InvitationDetailView({
    super.key,
    required this.walletId,
    required this.invitationId,
  });

  @override
  State<InvitationDetailView> createState() => _InvitationDetailViewState();
}

class _InvitationDetailViewState extends State<InvitationDetailView> {
  static const Color _primaryGreen = Color(0xFF13543B);
  static const Color _softGreenBg = Color(0xFFEAF7F0);
  static const Color _softMintTint = Color(0xFFEFFBF4);
  static const Color _pageBg = Color(0xFFF6F8F7);
  static const Color _tileBg = Color(0xFFF5F7F8);
  static const Color _borderColor = Color(0xFFE5EAE7);
  static const Color _textDark = Color(0xFF111827);
  static const Color _textMuted = Color(0xFF6B7280);
  static const Color _dangerRed = Color(0xFFDC2626);

  final CuanlistDb _db = CuanlistDb();

  bool _isProcessing = false;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';

  DocumentReference<Map<String, dynamic>> get _invitationRef =>
      FirebaseFirestore.instance
          .collection('invitations')
          .doc(widget.invitationId);

  DocumentReference<Map<String, dynamic>> get _walletRef =>
      FirebaseFirestore.instance.collection('wallets').doc(widget.walletId);

  String _formatRupiah(dynamic rawBalance) {
    final value = rawBalance is num
        ? rawBalance.toInt()
        : int.tryParse(rawBalance.toString()) ?? 0;

    final formatted = value.abs().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < formatted.length; i++) {
      if (i > 0 && (formatted.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(formatted[i]);
    }

    return '${value < 0 ? '-' : ''}Rp ${buffer.toString()}';
  }

  String _formatInvitedDate(dynamic createdAt) {
    DateTime? date;

    if (createdAt is Timestamp) {
      date = createdAt.toDate();
    } else if (createdAt is DateTime) {
      date = createdAt;
    }

    if (date == null) return 'Baru saja diundang';

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _roleLabel(String role) {
    switch (role.toLowerCase()) {
      case Role.editor:
        return 'Editor';
      case Role.viewer:
        return 'Viewer';
      default:
        return 'Anggota';
    }
  }

  List<_PermissionItem> _permissionsForRole(String role) {
    switch (role.toLowerCase()) {
      case Role.viewer:
        return const [
          _PermissionItem(
            title: 'Melihat saldo dompet',
            subtitle: 'Memantau saldo terkini secara real-time.',
          ),
          _PermissionItem(
            title: 'Melihat riwayat transaksi',
            subtitle: 'Melihat pemasukan, pengeluaran, dan transfer.',
          ),
          _PermissionItem(
            title: 'Melihat laporan keuangan',
            subtitle: 'Memantau laporan arus kas dompet.',
          ),
        ];

      case Role.editor:
        return const [
          _PermissionItem(
            title: 'Melihat saldo dompet',
            subtitle: 'Memantau saldo terkini secara real-time.',
          ),
          _PermissionItem(
            title: 'Melihat riwayat transaksi',
            subtitle: 'Melihat seluruh aktivitas dompet.',
          ),
          _PermissionItem(
            title: 'Menambah transaksi',
            subtitle: 'Mencatat pemasukan dan pengeluaran.',
          ),
          _PermissionItem(
            title: 'Melihat laporan keuangan',
            subtitle: 'Memantau laporan arus kas dompet.',
          ),
        ];

      default:
        return const [
          _PermissionItem(
            title: 'Akses pemilik dompet',
            subtitle: 'Mengelola dompet dan anggota.',
          ),
          _PermissionItem(
            title: 'Mengelola transaksi',
            subtitle: 'Mengatur pemasukan, pengeluaran, dan transfer.',
          ),
        ];
    }
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? _dangerRed : _primaryGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.walletId == null ||
        widget.walletId!.isEmpty ||
        widget.invitationId == null ||
        widget.invitationId!.isEmpty ||
        _uid.isEmpty) {
      return Scaffold(
        backgroundColor: _pageBg,
        appBar: _buildTopBar(context),
        body: const Center(
          child: Text(
            'Data undangan tidak valid. Silakan login kembali.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _textMuted),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _pageBg,
      appBar: _buildTopBar(context),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _invitationRef.snapshots(),
        builder: (context, invitationSnapshot) {
          if (invitationSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _primaryGreen),
            );
          }

          if (invitationSnapshot.hasError) {
            return _errorView(
              'Gagal memuat undangan: ${invitationSnapshot.error}',
            );
          }

          if (!invitationSnapshot.hasData || !invitationSnapshot.data!.exists) {
            return _errorView('Undangan tidak ditemukan atau sudah dihapus.');
          }

          final invitation = invitationSnapshot.data!.data()!;

          if (invitation['walletId'] != widget.walletId) {
            return _errorView('Undangan tidak sesuai dengan dompet.');
          }

          if ((invitation['inviteeEmail'] ?? '').toString().toLowerCase() !=
              (FirebaseAuth.instance.currentUser?.email ?? '').toLowerCase()) {
            return _errorView('Undangan ini bukan ditujukan kepada akun Anda.');
          }

          final walletRef = FirebaseFirestore.instance
              .collection('wallets')
              .doc(widget.walletId);

          return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: walletRef.get(),
            builder: (context, walletSnapshot) {
              if (walletSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: _primaryGreen),
                );
              }

              if (!walletSnapshot.hasData || !walletSnapshot.data!.exists) {
                return _errorView('Dompet tidak ditemukan.');
              }

              final wallet = Wallet.fromDoc(walletSnapshot.data!);

              return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(invitation['invitedBy'])
                    .get(),
                builder: (context, inviterSnapshot) {
                  User? inviter;

                  if (inviterSnapshot.hasData && inviterSnapshot.data!.exists) {
                    inviter = User.fromDoc(inviterSnapshot.data!);
                  }

                  final invitationModel = Invitation.fromDoc(
                    invitationSnapshot.data!,
                  );

                  return _buildInvitationContent(
                    context: context,
                    invitation: invitationModel,
                    wallet: wallet,
                    inviter: inviter,
                    isProcessing: _isProcessing,
                    onAccept: _acceptInvitation,
                    onReject: _confirmReject,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _errorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _textMuted, fontSize: 14),
        ),
      ),
    );
  }


  Widget _buildInvitationContent({
    required BuildContext context,
    required Invitation invitation,
    required Wallet wallet,
    required User? inviter,
    required bool isProcessing,
    required VoidCallback onAccept,
    required VoidCallback onReject,
  }) {
    final permissions = _permissionsForRole(invitation.role);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. HERO CARD DOMPET
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [_softMintTint, Colors.white, Colors.white],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: _primaryGreen,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A34A),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.group_add_rounded,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                _statusBadge(invitation.status),

                const SizedBox(height: 12),

                Text(
                  wallet.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                    letterSpacing: -0.3,
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _tileBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: _textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatInvitedDate(wallet.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: _textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 2. INFORMASI PENGUNDANG DAN SALDO
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: _softGreenBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: _primaryGreen,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Diundang oleh',
                            style: TextStyle(fontSize: 12, color: _textMuted),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            inviter?.name ?? 'Pemilik Dompet',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),

                          const SizedBox(height: 2),

                          Text(
                            inviter?.email ?? invitation.invitedBy,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _softGreenBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: const Text(
                        'Pemilik',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1, color: _borderColor),
                ),

                // SALDO REAL-TIME
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _tileBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text(
                            'Saldo Terkini Kas',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: _textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 5),
                          Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: Color(0xFF16A34A),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      Text(
                        _formatRupiah(wallet.balance),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _primaryGreen,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
        
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _softGreenBg,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        size: 18,
                        color: _primaryGreen,
                      ),
                    ),

                    const SizedBox(width: 10),

                    const Expanded(
                      child: Text(
                        'Hak Akses Anggota',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _softGreenBg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Text(
                        _roleLabel(invitation.role),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                ...permissions.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _tileBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            margin: const EdgeInsets.only(top: 1),
                            decoration: const BoxDecoration(
                              color: Color(0xFF16A34A),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: _textDark,
                                  ),
                                ),

                                const SizedBox(height: 2),

                                Text(
                                  item.subtitle,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: _textMuted,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 18),
        
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                disabledBackgroundColor: _primaryGreen.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              onPressed: isProcessing ? null : onAccept,

              icon: isProcessing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline_rounded, size: 19),

              label: Text(
                isProcessing ? 'Memproses...' : 'Terima Undangan',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),
        
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _dangerRed,
                side: const BorderSide(color: _borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              onPressed: isProcessing ? null : onReject,

              icon: const Icon(Icons.close_rounded, size: 18),

              label: const Text(
                'Tolak Undangan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),

          const SizedBox(height: 14),
        
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _tileBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _borderColor),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: _textMuted),

                SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Dengan menerima undangan, Anda menyetujui '
                    'transparansi pencatatan kas bersama seluruh '
                    'anggota dan ketentuan perlindungan data '
                    'keuangan Cuanlist.',
                    style: TextStyle(
                      fontSize: 12,
                      color: _textMuted,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAcceptButton() {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _isProcessing ? null : _acceptInvitation,
        icon: _isProcessing
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.check_circle_outline_rounded, size: 19),
        label: Text(
          _isProcessing ? 'Memproses...' : 'Terima Undangan',
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildRejectButton() {
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: _dangerRed,
          side: const BorderSide(color: _borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: _isProcessing ? null : _confirmReject,
        icon: const Icon(Icons.close_rounded, size: 18),
        label: const Text(
          'Tolak Undangan',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _acceptInvitation() async {
    if (_isProcessing) return;

    if (_uid.isEmpty) {
      _showMessage('Silakan login terlebih dahulu.', error: true);
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final invitationSnapshot = await _invitationRef.get();

      if (!invitationSnapshot.exists) {
        throw StateError('Undangan sudah tidak tersedia.');
      }

      final data = invitationSnapshot.data()!;

      if (data['walletId'] != widget.walletId) {
        throw StateError('Undangan tidak sesuai dengan dompet.');
      }

      final currentEmail = FirebaseAuth.instance.currentUser?.email
          ?.toLowerCase();

      if (currentEmail == null ||
          data['inviteeEmail']?.toString().toLowerCase() != currentEmail) {
        throw StateError('Undangan bukan milik akun Anda.');
      }

      if (data['status'] != InvitationStatus.pending) {
        throw StateError('Undangan sudah tidak aktif.');
      }

      final walletSnapshot = await _walletRef.get();

      if (!walletSnapshot.exists) {
        throw StateError('Dompet sudah tidak tersedia.');
      }

      final walletData = walletSnapshot.data()!;

      final memberIds = List<String>.from(walletData['memberIds'] ?? []);

      if (memberIds.contains(_uid)) {
        throw StateError('Anda sudah menjadi anggota dompet.');
      }

      final invitation = Invitation.fromDoc(invitationSnapshot);

      await _db.acceptInvitation(invitation, _uid);

      if (!mounted) return;

      _showMessage('Berhasil bergabung dengan dompet!');

      Navigator.pop(context, true);
    } catch (e) {
      _showMessage('Gagal menerima undangan: $e', error: true);
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _confirmReject() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Tolak Undangan?',
            style: TextStyle(fontWeight: FontWeight.w700, color: _textDark),
          ),
          content: const Text(
            'Apakah Anda yakin ingin menolak undangan dompet ini? '
            'Undangan akan dihapus dan Anda tidak dapat bergabung '
            'melalui undangan tersebut.',
            style: TextStyle(color: _textMuted, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal', style: TextStyle(color: _textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _dangerRed,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Ya, Tolak'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _rejectInvitation();
    }
  }

  Future<void> _rejectInvitation() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final snapshot = await _invitationRef.get();

      if (!snapshot.exists) {
        throw StateError('Undangan sudah tidak tersedia.');
      }

      final data = snapshot.data()!;

      if (data['walletId'] != widget.walletId) {
        throw StateError('Undangan tidak sesuai dengan dompet.');
      }

      final currentEmail = FirebaseAuth.instance.currentUser?.email
          ?.toLowerCase();

      if (currentEmail == null ||
          data['inviteeEmail']?.toString().toLowerCase() != currentEmail) {
        throw StateError('Anda tidak berhak menolak undangan ini.');
      }

      if (data['status'] != InvitationStatus.pending) {
        throw StateError('Undangan sudah tidak aktif.');
      }

      await _db.rejectInvitation(widget.invitationId!);

      if (!mounted) return;

      _showMessage('Undangan berhasil ditolak.');

      Navigator.pop(context, true);
    } catch (e) {
      _showMessage('Gagal menolak undangan: $e', error: true);
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Widget _statusBadge(String status) {
    final normalizedStatus = status.toLowerCase();

    final Color backgroundColor;
    final Color foregroundColor;
    final String label;
    final IconData icon;

    switch (normalizedStatus) {
      case 'pending':
        backgroundColor = const Color(0xFFFEF3C7);
        foregroundColor = const Color(0xFFB45309);
        label = 'Menunggu Respons';
        icon = Icons.schedule_rounded;
        break;

      case 'accepted':
        backgroundColor = _softGreenBg;
        foregroundColor = _primaryGreen;
        label = 'Diterima';
        icon = Icons.check_circle_rounded;
        break;

      case 'rejected':
        backgroundColor = const Color(0xFFFEE2E2);
        foregroundColor = _dangerRed;
        label = 'Ditolak';
        icon = Icons.cancel_rounded;
        break;

      default:
        backgroundColor = _tileBg;
        foregroundColor = _textMuted;
        label = status;
        icon = Icons.info_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _tileBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: _textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: _textMuted, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _tileBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, size: 16, color: _textMuted),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Dengan menerima undangan, Anda menyetujui '
              'transparansi pencatatan kas bersama seluruh '
              'anggota dan ketentuan perlindungan data '
              'keuangan Cuanlist.',
              style: TextStyle(fontSize: 12, color: _textMuted, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildTopBar(BuildContext context) {
    return AppBar(
      backgroundColor: _pageBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _borderColor),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: _textDark,
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Detail Undangan',
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: _textDark,
        ),
      ),
    );
  }
}

class _PermissionItem {
  final String title;
  final String subtitle;

  const _PermissionItem({required this.title, required this.subtitle});
}