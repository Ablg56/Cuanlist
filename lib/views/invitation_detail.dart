import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class InvitationDetailView extends StatelessWidget {
  final String? walletId;
  final String? invitationId;

  const InvitationDetailView({
    super.key,
    required this.walletId,
    required this.invitationId,
  });

  @override
  Widget build(BuildContext context) {
    // Validasi jika data ID tidak ada/terkirim dengan benar
    if (walletId == null || invitationId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Undangan')),
        body: const Center(
          child: Text('Data undangan tidak valid atau rusak.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Undangan Kolaborasi Dompet'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('invitations')
            .doc(invitationId)
            .get(),
        builder: (context, snapshot) {
          // 1. Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Error state
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }

          // 3. Jika dokumen tidak ditemukan
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text('Undangan tidak ditemukan atau sudah kadaluarsa.'),
            );
          }

          // Ambil data dari dokumen Firestore
          final data = snapshot.data!.data() as Map<String, dynamic>;
          final walletName = data['walletName'] ?? 'Dompet Tanpa Nama';
          final invitedBy = data['invitedBy'] ?? 'Seseorang';
          final role = data['role'] ?? 'editor';
          final status = data['status'] ?? 'pending';

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Card Informasi Undangan
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Anda Mendapatkan Undangan!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                        const Divider(height: 24),
                        Text('Nama Dompet: $walletName',
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('Peran (Role): $role',
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('Status: $status',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: status == 'pending'
                                  ? Colors.orange
                                  : Colors.green,
                            )),
                      ],
                    ),
                  ),
                ),
                const Spacer(),

                // Tombol Aksi (Terima / Tolak)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          // TODO: Tambahkan fungsi tolak undangan di sini
                          Navigator.pop(context);
                        },
                        child: const Text('Tolak'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          // TODO: Tambahkan fungsi terima undangan di sini
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Undangan berhasil diterima!')),
                          );
                          Navigator.pop(context);
                        },
                        child: const Text('Terima'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}