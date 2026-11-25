import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../palete/color_palet.dart';
import '../profile/profile_locator.dart';
import '../profile/profile_repository.dart';
import '../profile/profile_logic.dart';

class KelolaProfil extends StatefulWidget {
  const KelolaProfil({super.key});

  @override
  State<KelolaProfil> createState() => _KelolaProfilState();
}

class _KelolaProfilState extends State<KelolaProfil> {
  final _formKey = GlobalKey<FormState>();
  final ProfileRepository _profileRepo = profileRepository;

  late final TextEditingController _namaController;
  late final TextEditingController _statusController;

  ProfileData? _profile;
  String? _initialName;
  String? _initialStatus;
  bool _loading = true;
  String? _error;
  bool _saving = false;
  bool _picking = false;
  Uint8List? _pickedBytes;
  bool _removePhoto = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController();
    _statusController = TextEditingController();
    _namaController.addListener(_onNamaChanged);
    _statusController.addListener(_onStatusChanged);
    _muatProfil();
    _pulihkanDataHilang();
  }

  @override
  void dispose() {
    _namaController.removeListener(_onNamaChanged);
    _statusController.removeListener(_onStatusChanged);
    _namaController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  void _onNamaChanged() {
    setState(() {});
  }

  void _onStatusChanged() {
    setState(() {});
  }

  Future<void> _muatProfil() async {
    try {
      final profile = await _profileRepo.loadProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _initialName = profile.name;
        _initialStatus = profile.status;
        _namaController.text = profile.name;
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

  bool get _adaPerubahan {
    if (_profile == null) return false;
    return hasProfileChanges(
      originalName: _initialName!,
      newName: _namaController.text,
      originalStatus: _initialStatus!,
      newStatus: _statusController.text,
      hasPickedBytes: _pickedBytes != null,
      removePhoto: _removePhoto,
      hasExistingPhoto:
          _profile?.photoUrl?.isNotEmpty ?? false,
    );
  }

  Future<void> _simpanProfil() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_adaPerubahan) return;

    setState(() => _saving = true);

    try {
      await _profileRepo.saveProfile(
        name: _namaController.text.trim(),
        status: _statusController.text.trim(),
        newAvatarBytes: _pickedBytes,
        removeAvatar: _removePhoto,
        oldAvatarPath: _profile?.avatarPath,
        newAvatarPath: null,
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

  Future<void> _pilihFoto(ImageSource source) async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 90,
        preferredCameraDevice:
            source == ImageSource.camera ? CameraDevice.front : CameraDevice.rear,
      );
      if (!mounted) return;
      if (picked != null) {
        await _cropImage(picked, isCamera: source == ImageSource.camera);
      }
      // Pembatalan (picked == null): tidak ada pesan apa pun.
    } catch (e) {
      if (!mounted) return;
      debugPrint(e.runtimeType.toString());
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka kamera'),
          backgroundColor: ColorsPalet.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _picking = false);
      }
    }
  }

  Future<void> _pulihkanDataHilang() async {
    try {
      final lostData = await ImagePicker().retrieveLostData();
      if (!mounted) return;
      if (!lostData.isEmpty && lostData.file != null) {
        await _cropImage(lostData.file!, isCamera: true);
      }
    } catch (_) {
      // Aman bila tidak ada hasil yang dikembalikan.
    }
  }

  Future<void> _cropImage(XFile imageFile, {required bool isCamera}) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      maxWidth: 512,
      maxHeight: 512,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Foto',
          toolbarColor: ColorsPalet.primaryTeal,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: true,
        ),
      ],
    );
    if (!mounted) return;
    if (cropped != null) {
      final bytes = File(cropped.path).readAsBytesSync();
      // Hapus berkas sementara setelah byte dibaca (cache, bukan asli pengguna).
      try {
        await File(cropped.path).delete();
      } catch (_) {
        // Abaikan kegagalan penghapusan berkas hasil crop.
      }
      if (isCamera) {
        try {
          await File(imageFile.path).delete();
        } catch (_) {
          // Abaikan kegagalan penghapusan berkas asli kamera (salinan cache).
        }
      }
      setState(() {
        _pickedBytes = bytes;
        _removePhoto = false;
      });
    }
  }

  Future<void> _confirmDeleteAvatar() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Foto Profil?'),
        content: const Text(
          'Foto profil akan dihapus setelah Anda menekan Simpan Perubahan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (konfirmasi == true) {
      setState(() {
        _removePhoto = _profile?.photoUrl?.isNotEmpty ?? false;
        _pickedBytes = null;
      });
    }
  }

  void _bukaBottomSheetFoto() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(
              Icons.photo_camera_outlined,
              color: ColorsPalet.primaryNavy,
            ),
            title: const Text('Ambil foto'),
            onTap: () {
              Navigator.pop(ctx);
              _pilihFoto(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.photo_library_outlined,
              color: ColorsPalet.primaryNavy,
            ),
            title: const Text('Pilih dari galeri'),
            onTap: () {
              Navigator.pop(ctx);
              _pilihFoto(ImageSource.gallery);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final profilePhotoUrl = _profile?.photoUrl;
    final hasExistingPhoto = profilePhotoUrl != null && profilePhotoUrl.isNotEmpty;

    final preview = avatarPreview(
      hasPickedBytes: _pickedBytes != null,
      removePhoto: _removePhoto,
      hasExistingPhoto: hasExistingPhoto,
    );

    Widget avatarChild;
    switch (preview) {
      case AvatarPreview.picked:
        avatarChild = Image.memory(
          _pickedBytes!,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
        );
      case AvatarPreview.existing:
        avatarChild = Image.network(
          profilePhotoUrl!,
          width: 96,
          height: 96,
          fit: BoxFit.cover,
        );
      case AvatarPreview.none:
        avatarChild = const Icon(
          Icons.person,
          size: 55,
          color: ColorsPalet.primaryTeal,
        );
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
              onPressed: _picking ? null : _bukaBottomSheetFoto,
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        if (preview != AvatarPreview.none)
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
                onPressed: _confirmDeleteAvatar,
                padding: EdgeInsets.zero,
              ),
            ),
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
                validator: validateName,
              ),
              const SizedBox(height: 18),
              _buildField(
                label: 'Status',
                hint: 'Masukkan status',
                controller: _statusController,
                icon: Icons.badge_outlined,
                validator: validateStatus,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saving || _picking || !_adaPerubahan ? null : _simpanProfil,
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

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
    String? Function(String?)? validator,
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
          validator: validator,
        ),
      ],
    );
  }
}
