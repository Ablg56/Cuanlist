
import 'package:flutter/material.dart';
import '../palete/color_palet.dart';

class KelolaProfil extends StatefulWidget {
  const KelolaProfil({super.key});

  @override
  State<KelolaProfil> createState() => _KelolaProfilState();
}

class _KelolaProfilState extends State<KelolaProfil> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  late final TextEditingController _statusController;

  @override
  void initState() {
    super.initState();

    _namaController = TextEditingController(text: 'Vestia Zeta');
    _emailController = TextEditingController(text: 'vestzeta@email.com');
    _statusController =
        TextEditingController(text: 'Mahasiswa / Personal');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  void _simpanProfil() {
    if (!_formKey.currentState!.validate()) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perubahan berhasil disimpan!'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: ColorsPalet.primaryNavy,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFE6E8F0)),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label tidak boleh kosong';
            }
            if (label == 'Email' && !value.contains('@')) {
              return 'Format email tidak valid';
            }
            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'Kelola Profil',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: ColorsPalet.primaryNavy,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: ColorsPalet.primaryNavy,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 48,
                      backgroundColor: Color(0xFFE0F2F1),
                      child: Icon(
                        Icons.person,
                        size: 55,
                        color: ColorsPalet.primaryTeal,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Edit Informasi Profil',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: ColorsPalet.primaryNavy,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              _buildField(
                label: 'Nama Lengkap',
                hint: 'Masukkan nama',
                controller: _namaController,
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 18),
              _buildField(
                label: 'Email',
                hint: 'Masukkan email',
                controller: _emailController,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 18),
              _buildField(
                label: 'Status',
                hint: 'Contoh: Mahasiswa / Personal',
                controller: _statusController,
                icon: Icons.badge_outlined,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _simpanProfil,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsPalet.primaryTeal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Simpan Perubahan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
