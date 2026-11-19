import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../palete/color_palet.dart';
import '../profile/profile_locator.dart';
import '../profile/profile_repository.dart';

class KelolaProfil extends StatefulWidget {
  const KelolaProfil({super.key});

  @override
  State<KelolaProfil> createState() => _KelolaProfilState();
}

class _KelolaProfilState extends State<KelolaProfil> {
  final _formKey = GlobalKey<FormState>();
  final ProfileRepository _profileRepo = profileRepository;

  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  late final TextEditingController _statusController;

  ProfileData? _profile;
  bool _loading = true;
  String? _error;
  bool _saving = false;
  XFile? _selectedImage;
  bool _removeAvatarPending = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _emailController = TextEditingController();
    _statusController = TextEditingController();
    _muatProfil();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  Future<void> _muatProfil() async {
    try {
      final profile = await _profileRepo.loadProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _namaController.text = profile.name;
        _emailController.text = profile.email;
        _statusController.text = profile.status;
        _loading = false;
        _error = null;
      });
    } on ProfileFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Gagal memuat profil, coba lagi';
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (!mounted) return;
      if (picked != null) {
        setState(() => _selectedImage = picked);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memilih foto, coba lagi'),
          backgroundColor: ColorsPalet.error,
        ),
      );
    }
  }

  bool get _adaPerubahan {
    if (_profile == null) return false;
    return _namaController.text.trim() != _profile!.name.trim() ||
        _selectedImage != null ||
        _removeAvatarPending;
  }

  Future<void> _simpanProfil() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_adaPerubahan) return;

    setState(() => _saving = true);

    try {
      await _profileRepo.saveProfile(
        name: _namaController.text.trim(),
        newAvatarBytes: _selectedImage != null
            ? await _selectedImage!.readAsBytes()
            : null,
        removeAvatar: _removeAvatarPending,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perubahan berhasil disimpan!'),
          backgroundColor: ColorsPalet.primaryTeal,
        ),
      );
      if (!mounted) return;
      Navigator.pop(context);
    } on ProfileFailure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: ColorsPalet.error,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan profil, coba lagi'),
          backgroundColor: ColorsPalet.error,
        ),
      );
    }
  }

  Widget _buildAvatar() {
    final profilePhotoUrl = _profile?.photoUrl;
    final selectedImage = _selectedImage;
    final showDelete =
        (profilePhotoUrl != null && profilePhotoUrl.isNotEmpty) ||
        selectedImage != null;

    Widget avatarChild;
    if (selectedImage != null) {
      avatarChild = Image.file(
        File(selectedImage.path),
        width: 96,
        height: 96,
        fit: BoxFit.cover,
      );
    } else {
      final url = profilePhotoUrl;
      if (url != null && url.isNotEmpty) {
        avatarChild = Image.network(
          url,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.person,
            size: 55,
            color: ColorsPalet.primaryTeal,
          ),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          },
        );
      } else {
        avatarChild = const Icon(
          Icons.person,
          size: 55,
          color: ColorsPalet.primaryTeal,
        );
      }
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: ColorsPalet.backgroundLight,
          child: ClipOval(child: avatarChild),
        ),
        Positioned(
          right: -6,
          bottom: -6,
          child: CircleAvatar(
            radius: 18,
            backgroundColor: ColorsPalet.primaryTeal,
            child: IconButton(
              icon: const Icon(
                Icons.camera_alt,
                size: 20,
                color: Colors.white,
              ),
              onPressed: _pickImage,
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        if (showDelete)
          Positioned(
            left: -6,
            bottom: -6,
            child: CircleAvatar(
              radius: 18,
              backgroundColor: ColorsPalet.error,
              child: IconButton(
                icon: const Icon(
                  Icons.delete,
                  size: 20,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _selectedImage = null;
                    if (profilePhotoUrl != null && profilePhotoUrl.isNotEmpty) {
                      _removeAvatarPending = true;
                    }
                  });
                },
                padding: EdgeInsets.zero,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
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
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            filled: true,
            fillColor: enabled ? Colors.white : ColorsPalet.tabBackground,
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
            return null;
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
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
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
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
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: ColorsPalet.error,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: ColorsPalet.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  _muatProfil();
                },
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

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
                    _buildAvatar(),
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
                hint: 'Email',
                controller: _emailController,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                enabled: false,
              ),
              const SizedBox(height: 18),
              _buildField(
                label: 'Status',
                hint: 'Status',
                controller: _statusController,
                icon: Icons.badge_outlined,
                enabled: false,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saving || !_adaPerubahan ? null : _simpanProfil,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsPalet.primaryTeal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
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
