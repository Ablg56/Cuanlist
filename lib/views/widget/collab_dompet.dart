
import 'package:flutter/material.dart';

import '../../models.dart';
import '../../palete/color_palet.dart';

class ColabPage extends StatefulWidget {
  final Future<void> Function(String email, String role) onInvite;

  const ColabPage({
    super.key,
    required this.onInvite,
  });

  @override
  State<ColabPage> createState() => _ColabPageState();
}

class _ColabPageState extends State<ColabPage> {
  final TextEditingController _emailController =
      TextEditingController();

  bool _isLoading = false;
  String? _emailError;

  String _selectedRole = Role.editor;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? validateEmail(String email) {
    if (email.trim().isEmpty) {
      return 'Email wajib diisi';
    }

    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!regex.hasMatch(email.trim())) {
      return 'Format email tidak valid';
    }

    return null;
  }

  Future<void> _submitEmail() async {
    final email = _emailController.text.trim();

    final error = validateEmail(email);

    if (error != null) {
      setState(() => _emailError = error);
      return;
    }

    setState(() {
      _emailError = null;
      _isLoading = true;
    });

    try {
      await widget.onInvite(email, _selectedRole);

      if (!mounted) return;

      _emailController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Undangan berhasil diproses'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim undangan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Undang Anggota',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: ColorsPalet.primaryNavy,
          ),
        ),

        const SizedBox(height: 10),

        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Email anggota',
            hintText: 'contoh@email.com',
            prefixIcon: const Icon(Icons.email_outlined),
            border: const OutlineInputBorder(),
            errorText: _emailError,
          ),
          onChanged: (_) {
            if (_emailError != null) {
              setState(() => _emailError = null);
            }
          },
          onSubmitted: (_) => _submitEmail(),
        ),

        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: _selectedRole,
          decoration: const InputDecoration(
            labelText: 'Role anggota',
            prefixIcon: Icon(Icons.admin_panel_settings_outlined),
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(
              value: Role.editor,
              child: Text('Editor'),
            ),
            DropdownMenuItem(
              value: Role.viewer,
              child: Text('Viewer'),
            ),
          ],
          onChanged: _isLoading
              ? null
              : (value) {
                  if (value != null) {
                    setState(() => _selectedRole = value);
                  }
                },
        ),

        const SizedBox(height: 6),

        Text(
          _selectedRole == Role.editor
              ? 'Editor dapat mengelola dompet dan transaksi.'
              : 'Viewer hanya dapat melihat informasi dompet.',
          style: const TextStyle(
            fontSize: 12,
            color: ColorsPalet.textSecondary,
          ),
        ),

        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorsPalet.primaryNavy,
              foregroundColor: Colors.white,
            ),
            onPressed: _isLoading ? null : _submitEmail,
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Kirim Undangan'),
          ),
        ),
      ],
    );
  }
}
