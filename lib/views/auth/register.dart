import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_locator.dart';
import '../../auth/auth_repository.dart';
import '../../palete/color_palet.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/google_button.dart';
import 'widgets/primary_button.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _agreed = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await authRepository.register(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
      );
      if (!mounted) return;
      context.go('/beranda');
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Terjadi kesalahan, coba lagi');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSignInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await authRepository.signInWithGoogle();
      if (!mounted) return;
      context.go('/beranda');
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Terjadi kesalahan, coba lagi');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Nama tidak boleh kosong';
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email wajib diisi';
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Kata sandi wajib diisi';
    if (value.length < 6) return 'Kata sandi minimal 6 karakter';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Konfirmasi kata sandi wajib diisi';
    if (value != _passwordController.text) {
      return 'Konfirmasi kata sandi harus sama';
    }
    return null;
  }

  void _handleAgreementChanged(bool? v) {
    if (_isLoading) return;
    setState(() => _agreed = v ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: ColorsPalet.primaryTeal,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.account_balance_wallet,
                        color: ColorsPalet.cardWhite,
                        size: 28,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: ColorsPalet.successGreen,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: ColorsPalet.cardWhite,
                          width: 2,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.star,
                          color: ColorsPalet.cardWhite,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Cuanlist',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: ColorsPalet.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Kelola Finansial Pribadi & Bersama Tanpa Ribet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColorsPalet.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Catat pengeluaran harian, atur anggaran kantong, dan kelola kas '
                'bersama teman sekamar atau organisasi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: ColorsPalet.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              // Segmented control (Daftar aktif)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: ColorsPalet.backgroundLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ColorsPalet.border, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentButton(
                        label: 'Masuk',
                        active: false,
                        onTap: () => context.go('/masuk'),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 28,
                      color: ColorsPalet.border,
                    ),
                    Expanded(
                      child: _SegmentButton(
                        label: 'Daftar Akun Baru',
                        active: true,
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Form card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ColorsPalet.cardWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ColorsPalet.border, width: 1),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Nama Lengkap',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.02,
                          color: ColorsPalet.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AuthTextField(
                        label: '',
                        hint: 'cth: Muhammad Felix',
                        controller: _nameController,
                        iconLeft: Icons.person_outline,
                        textInputAction: TextInputAction.next,
                        validator: _validateName,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Email atau No. WhatsApp',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.02,
                          color: ColorsPalet.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AuthTextField(
                        label: '',
                        hint: 'nama@email.com atau 0812...',
                        controller: _emailController,
                        iconLeft: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Kata Sandi Baru',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.02,
                          color: ColorsPalet.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AuthTextField(
                        label: '',
                        hint: 'Minimal 8 karakter (huruf & angka)',
                        controller: _passwordController,
                        iconLeft: Icons.lock_outline,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        validator: _validatePassword,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Konfirmasi Kata Sandi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.02,
                          color: ColorsPalet.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AuthTextField(
                        label: '',
                        hint: 'Ulangi kata sandi',
                        controller: _confirmPasswordController,
                        iconLeft: Icons.lock_outline,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        validator: _validateConfirmPassword,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: _agreed,
                            onChanged: _handleAgreementChanged,
                            activeColor: ColorsPalet.primaryTeal,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Saya menyetujui Syarat & Ketentuan serta Kebijakan '
                              'Privasi Cuanlist.',
                              style: TextStyle(
                                fontSize: 12,
                                color: ColorsPalet.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: ColorsPalet.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: 'Daftar Akun Sekarang',
                        onPressed: _agreed ? _handleRegister : null,
                        isLoading: _isLoading,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: ColorsPalet.border,
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              'ATAU DAFTAR LEBIH CEPAT DENGAN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: ColorsPalet.textSecondary,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: ColorsPalet.border,
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GoogleButton(
                        label: 'Daftar dengan Google',
                        onPressed: _handleSignInWithGoogle,
                        isLoading: _isLoading,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Sudah punya akun? ',
                    style: TextStyle(
                      fontSize: 12,
                      color: ColorsPalet.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: _isLoading ? null : () => context.go('/masuk'),
                    child: const Text(
                      'Masuk',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: ColorsPalet.primaryTeal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: active ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? ColorsPalet.cardWhite : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: active
                ? Border.all(color: ColorsPalet.border, width: 1)
                : null,
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active
                  ? ColorsPalet.primaryTeal
                  : ColorsPalet.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
