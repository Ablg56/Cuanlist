import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/notification_service.dart';

import '../../auth/auth_locator.dart';
import '../../auth/auth_repository.dart';
import '../../palete/color_palet.dart';
import 'widgets/auth_logo.dart';
import 'widgets/auth_tab_switcher.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/google_button.dart';
import 'widgets/primary_button.dart';
import 'widgets/validators.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _rememberMe = true;
  String? _errorMessage;
  bool _hasSubmitted = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_clearErrorOnType);
    _passwordController.addListener(_clearErrorOnType);
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearErrorOnType() {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  Future<void> _handleSignIn() async {
    setState(() => _hasSubmitted = true);
    if (!_formKey.currentState!.validate()) {
      _focusFirstError();
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await authRepository.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      await NotificationService.initialize();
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
      _hasSubmitted = true;
    });
    try {
      await authRepository.signInWithGoogle();
      await NotificationService.initialize();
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

  void _focusFirstError() {
    final emailError = validateEmail(_emailController.text);
    if (emailError != null) {
      _emailFocus.requestFocus();
      return;
    }
    final pwError = _validatePassword(_passwordController.text);
    if (pwError != null) {
      _passwordFocus.requestFocus();
      return;
    }
  }

  String? _validateEmail(String? value) => validateEmail(value);

  String? _validatePassword(String? value) => validatePassword(value);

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
                activeIndex: 0,
                onSelectMasuk: () {},
                onSelectDaftar: () => context.go('/daftar'),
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
                        label: 'Email',
                        hint: 'cth: vestiazeta@email.com',
                        controller: _emailController,
                        focusNode: _emailFocus,
                        iconLeft: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 14),
                      AuthTextField(
                        label: 'Kata Sandi',
                        labelTrailing: const Text(
                          'Minimal 8 karakter',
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
                        textInputAction: TextInputAction.done,
                        validator: _validatePassword,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: _isLoading
                                ? null
                                : () => setState(
                                    () => _rememberMe = !_rememberMe,
                                  ),
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: _rememberMe
                                    ? ColorsPalet.primaryTeal
                                    : ColorsPalet.cardWhite,
                                border: Border.all(
                                  color: _rememberMe
                                      ? ColorsPalet.primaryTeal
                                      : ColorsPalet.border,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: _rememberMe
                                  ? const Icon(
                                      Icons.check,
                                      size: 12,
                                      color: ColorsPalet.cardWhite,
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Ingat Saya',
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorsPalet.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: _isLoading
                                ? null
                                : () => context.go('/lupa-sandi'),
                            child: const Text(
                              'Lupa Kata Sandi?',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: ColorsPalet.primaryTeal,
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
                        label: 'Masuk ke Cuanlist',
                        onPressed: _handleSignIn,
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
                              'ATAU MASUK LEBIH CEPAT DENGAN',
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
                        label: 'Lanjutkan dengan Google',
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
                      text: 'Dengan masuk atau mendaftar, Anda menyetujui ',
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
                    const TextSpan(text: ' Cuanlist Indonesia.'),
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
