import 'package:flutter/material.dart';

import 'widget/appbar_beranda.dart';

// 1. Definisikan StatefulWidget
class HistoryTransaksi extends StatefulWidget {
  const HistoryTransaksi({super.key});

  @override
  State<HistoryTransaksi> createState() => _HistoryTransaksiState();
}

class _HistoryTransaksiState extends State<HistoryTransaksi> {
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    // Dipanggil sekali saat widget pertama kali dibuat
    // Cocok untuk inisialisasi Controller, API call awal, dll.
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _incrementCounter() {
    setState(() {
      // Mengubah state dan memerintahkan UI untuk merender ulang
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        namaUser: 'Muhammad Felix',
        imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQCCki3YEfSOAQF7CTXlzes9B8gjnTYlAnJ3iXOThQpDQ&s=10',
        onNotificationTap: () {
          // Aksi ketika ikon notifikasi ditekan
        },
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Tombol telah ditekan sebanyak:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Tambah',
        child: const Icon(Icons.add),
      ),
    );
  }
}
