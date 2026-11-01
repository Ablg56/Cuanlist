import 'package:flutter/material.dart';

// 1. Definisikan StatefulWidget
class Akun extends StatefulWidget {
  const Akun({super.key});

  @override
  State<Akun> createState() => AkunState();
}

// 2. Definisikan State-nya
class AkunState extends State<Akun> {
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

  // --- FUNGSI / LOGIKA ---
  void _incrementCounter() {
    setState(() {
      // Mengubah state dan memerintahkan UI untuk merender ulang
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Template Stateful'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Tombol telah ditekan sebanyak:',
            ),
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