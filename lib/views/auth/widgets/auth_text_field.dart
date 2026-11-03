import 'package:flutter/material.dart';

import '../../../palete/color_palet.dart';

/// Input teks reusable untuk layar auth.
/// Mengikuti desain Stitch: tinggi 48dp, radius 8dp, label di atas field.
class AuthTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final IconData? iconLeft;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final bool obscureText;

  const AuthTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.iconLeft,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.obscureText = false,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscure = false;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  Color _borderColor(BuildContext context) {
    final hasError = widget.validator != null &&
        widget.validator!(widget.controller?.text) != null;
    if (hasError) return ColorsPalet.error;
    if (FocusScope.of(context).hasFocus) return ColorsPalet.primaryTeal;
    return ColorsPalet.border;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.02,
            color: ColorsPalet.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 48,
          child: TextFormField(
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            validator: widget.validator,
            obscureText: _obscure,
            style: const TextStyle(
              fontSize: 14,
              color: ColorsPalet.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(
                fontSize: 14,
                color: ColorsPalet.textSecondary,
              ),
              prefixIcon: widget.iconLeft != null
                  ? Icon(
                      widget.iconLeft,
                      size: 20,
                      color: ColorsPalet.textSecondary,
                    )
                  : null,
              suffixIcon: widget.obscureText
                  ? IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                        size: 20,
                        color: ColorsPalet.textSecondary,
                      ),
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                    )
                  : null,
              filled: true,
              fillColor: ColorsPalet.cardWhite,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: _borderColor(context), width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: _borderColor(context), width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: _borderColor(context), width: 1),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: ColorsPalet.error, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: ColorsPalet.error, width: 1),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
