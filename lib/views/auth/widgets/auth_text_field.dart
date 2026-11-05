import 'package:flutter/material.dart';

import '../../../palete/color_palet.dart';

/// Input teks reusable untuk layar auth.
/// Mengikuti desain Stitch: label di atas, radius 12, tidak ada tinggi paksa
/// (tinggi diatur oleh contentPadding, membesar otomatis saat errorText muncul).
class AuthTextField extends StatefulWidget {
  final String label;
  final Widget? labelTrailing;
  final String? hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final IconData? iconLeft;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final String? Function(String?)? validator;
  final bool obscureText;

  const AuthTextField({
    super.key,
    required this.label,
    this.labelTrailing,
    this.hint,
    this.controller,
    this.focusNode,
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ColorsPalet.textPrimary,
                ),
              ),
            ),
            if (widget.labelTrailing != null) ...[
              const SizedBox(width: 6),
              widget.labelTrailing!,
            ],
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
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
            ).copyWith(color: ColorsPalet.textSecondary.withValues(alpha: 0.6)),
            prefixIcon: widget.iconLeft != null
                ? Icon(
                    widget.iconLeft,
                    size: 20,
                    color: ColorsPalet.textSecondary.withValues(alpha: 0.6),
                  )
                : null,
            suffixIcon: widget.obscureText
                ? IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: ColorsPalet.textSecondary.withValues(alpha: 0.6),
                    ),
                    onPressed: () =>
                        setState(() => _obscure = !_obscure),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  )
                : null,
            filled: true,
            fillColor: ColorsPalet.backgroundLight,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: ColorsPalet.border, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: ColorsPalet.border, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: ColorsPalet.primaryTeal, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: ColorsPalet.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: ColorsPalet.error, width: 1),
            ),
            errorStyle: const TextStyle(
              fontSize: 12,
              color: ColorsPalet.error,
              height: 1.3,
            ),
            errorMaxLines: 2,
            isDense: true,
          ),
        ),
      ],
    );
  }
}
