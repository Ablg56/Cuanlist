import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_locator.dart';
import '../../auth/auth_repository.dart';
import '../../palete/color_palet.dart';
import 'widgets/auth_tab_switcher.dart';
import 'widgets/auth_logo.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/google_button.dart';
import 'widgets/primary_button.dart';
import 'widgets/validators.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _agreed = false;
  String? _errorMessage;
  int _strength = 0;
  String _strengthLabel = '';
  bool _hasSubmitted = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updateStrength);
    _nameController.addListener(_clearErrorOnType);
    _emailController.addListener(_clearErrorOnType);
    _passwordController.addListener(_clearErrorOnType);
    _confirmPasswordController.addListener(_clearErrorOnType);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_updateStrength);
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _clearErrorOnType() {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  void _updateStrength() {
    final pw = _passwordController.text;
    int score = 0;
    if (pw.length >= 8) score++;
    if (pw.contains(RegExp(r'[A-Z]')) && pw.contains(RegExp(r'[a-z]'))) score++;
    if (pw.contains(RegExp(r'[0-9]'))) score++;
    if (pw.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')) || pw.length >= 12) {
      score++;
    }
    score = score.clamp(0, 4);
    final label = switch (score) {
      0 => '',
      1 => 'Lemah',
      2 => 'Cukup',
      3 => 'Baik',
      _ => 'Kuat',
    };
    setState(() {
      _strength = score;
      _strengthLabel = label;
    });
  }

  Future<void> _handleRegister() async {
    setState(() => _hasSubmitted = true);
    if (!_formKey.currentState!.validate()) {
      _focusFirstError();
      return;
    }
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

  String? _validateName(String? value) => validateName(value);

  String? _validateEmail(String? value) => validateEmail(value);

  String? _validatePassword(String? value) =>
      validatePassword(value, minLength: 8);

  String? _validateConfirmPassword(String? value) =>
      validateConfirmPassword(value, _passwordController.text);

  void _focusFirstError() {
    if (validateName(_nameController.text) != null) {
      _nameFocus.requestFocus();
      return;
    }
    if (validateEmail(_emailController.text) != null) {
      _emailFocus.requestFocus();
      return;
    }
    if (validatePassword(_passwordController.text, minLength: 8) != null) {
      _passwordFocus.requestFocus();
      return;
    }
    if (validateConfirmPassword(
            _confirmPasswordController.text, _passwordController.text) !=
        null) {
      _confirmFocus.requestFocus();
      return;
    }
  }

  Widget _buildStrengthBar(int index) {
    final filled = index < _strength;
    final color = filled
        ? (_strength == 1 ? ColorsPalet.error : ColorsPalet.buttonPrimary)
        : ColorsPalet.border;
    return Expanded(
      child: Container(
        height: 4,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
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
              const AuthLogo(),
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
              const SizedBox(height: 4),
              const Text(
                'Kelola Finansial Pribadi & Bersama\nTanpa Ribet',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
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
                  fontSize: 13,
                  color: ColorsPalet.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              AuthTabSwitcher(
                activeIndex: 1,
                onSelectMasuk: () => context.go('/masuk'),
                onSelectDaftar: () {},
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),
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
                  autovalidateMode: _hasSubmitted
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AuthTextField(
                        label: 'Nama Lengkap',
                        hint: 'cth: Vestia Zeta',
                        controller: _nameController,
                        focusNode: _nameFocus,
                        iconLeft: Icons.person_outline,
                        textInputAction: TextInputAction.next,
                        validator: _validateName,
                      ),
                      const SizedBox(height: 14),
                      AuthTextField(
                        label: 'Email',
                        hint: 'nama@email.com',
                        controller: _emailController,
                        focusNode: _emailFocus,
                        iconLeft: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 14),
                      AuthTextField(
                        label: 'Kata Sandi Baru',
                        labelTrailing: const Text(
                          'Min. 8 karakter',
                          style: TextStyle(
                            fontSize: 11,
                            color: ColorsPalet.textSecondary,
                          ),
                        ),
                        hint: 'Masukkan kata sandi',
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        iconLeft: Icons.lock_outline,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        validator: _validatePassword,
                      ),
                      if (_passwordController.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              'Kekuatan Sandi',
                              style: TextStyle(
                                fontSize: 11,
                                color: ColorsPalet.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _strengthLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _strength == 1
                                    ? ColorsPalet.error
                                    : ColorsPalet.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _buildStrengthBar(0),
                            const SizedBox(width: 6),
                            _buildStrengthBar(1),
                            const SizedBox(width: 6),
                            _buildStrengthBar(2),
                            const SizedBox(width: 6),
                            _buildStrengthBar(3),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      AuthTextField(
                        label: 'Konfirmasi Kata Sandi',
                        hint: 'Ulangi kata sandi',
                        controller: _confirmPasswordController,
                        focusNode: _confirmFocus,
                        iconLeft: Icons.sync,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        validator: _validateConfirmPassword,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: _isLoading
                                ? null
                                : () =>
                                    setState(() => _agreed = !_agreed),
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: _agreed
                                    ? ColorsPalet.primaryTeal
                                    : ColorsPalet.cardWhite,
                                border: Border.all(
                                  color: _agreed
                                      ? ColorsPalet.primaryTeal
                                      : ColorsPalet.border,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: _agreed
                                  ? const Icon(
                                      Icons.check,
                                      size: 12,
                                      color: ColorsPalet.cardWhite,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: ColorsPalet.textSecondary,
                                  height: 1.4,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Saya menyetujui ',
                                  ),
                                  TextSpan(
                                    text: 'Syarat & Ketentuan',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: ColorsPalet.primaryTeal,
                                    ),
                                  ),
                                  const TextSpan(text: ' serta '),
                                  TextSpan(
                                    text: 'Kebijakan Privasi',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: ColorsPalet.primaryTeal,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: ' Cuanlist.',
                                  ),
                                ],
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
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 11,
                    color: ColorsPalet.textSecondary,
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(
                      text:
                          'Dengan masuk atau mendaftar, Anda menyetujui ',
                    ),
                    TextSpan(
                      text: 'Ketentuan Layanan',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ColorsPalet.primaryTeal,
                      ),
                    ),
                    const TextSpan(text: ' & '),
                    TextSpan(
                      text: 'Kebijakan Privasi',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: ColorsPalet.primaryTeal,
                      ),
                    ),
                    const TextSpan(
                      text: ' Cuanlist Indonesia.',
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: ColorsPalet.successGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Cuanlist v1.0',
                    style: TextStyle(
                      fontSize: 11,
                      color: ColorsPalet.textSecondary,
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


