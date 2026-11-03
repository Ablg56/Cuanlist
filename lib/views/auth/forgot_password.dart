import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../auth/auth_locator.dart';
import '../../auth/auth_repository.dart';
import '../../palete/color_palet.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/primary_button.dart';
import 'widgets/validators.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  bool _resetSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendReset() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _resetSent = false;
    });
    try {
      await authRepository.sendPasswordReset(email: _emailController.text.trim());
      if (!mounted) return;
      setState(() {
        _resetSent = true;
        _isLoading = false;
      });
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Terjadi kesalahan, coba lagi';
      });
    }
  }

  String? _validateEmail(String? value) => validateEmail(value);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsPalet.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              InkWell(
                onTap: () => context.go('/masuk'),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(
                    Icons.arrow_back_ios,
                    size: 20,
                    color: ColorsPalet.primaryTeal,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Lupa Kata Sandi',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: ColorsPalet.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Masukkan email yang terdaftar. Kami akan mengirimkan tautan untuk '
                'mengatur ulang kata sandi Anda.',
                style: TextStyle(
                  fontSize: 14,
                  color: ColorsPalet.textSecondary,
                  height: 1.5,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_resetSent) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: ColorsPalet.successGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Jika email terdaftar, tautan reset kata sandi telah '
                              'dikirim.',
                              style: TextStyle(
                                fontSize: 14,
                                color: ColorsPalet.textPrimary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ] else ...[
                      const Text(
                        'Email',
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
                        hint: 'cth: muhfelix@email.com',
                        controller: _emailController,
                        iconLeft: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 20),
                      if (_errorMessage != null) ...[
                        Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: ColorsPalet.error,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      PrimaryButton(
                        label: 'Kirim tautan reset',
                        onPressed: _resetSent ? null : _handleSendReset,
                        isLoading: _isLoading,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => context.go('/masuk'),
                    child: const Text(
                      'Kembali ke Masuk',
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
