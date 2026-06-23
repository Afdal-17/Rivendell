import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../models/user.dart';
import '../../services/user_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/glass_card.dart';

class UserFormScreen extends StatefulWidget {
  final User? user;
  const UserFormScreen({super.key, this.user});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _role = 'kasir';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _namaCtrl.text = widget.user!.nama;
      _usernameCtrl.text = widget.user!.username;
      _role = widget.user!.role;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final data = {
      'nama': _namaCtrl.text.trim(),
      'username': _usernameCtrl.text.trim(),
      'role': _role,
    };
    if (_passCtrl.text.isNotEmpty) {
      data['password'] = _passCtrl.text;
    }

    final isEdit = widget.user != null;
    final res = isEdit
        ? await UserService.update(widget.user!.id, data)
        : await UserService.create(data);

    setState(() => _isLoading = false);

    if (mounted) {
      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEdit ? 'User diperbarui' : 'User ditambahkan'), backgroundColor: AppColors.success));
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Gagal menyimpan'), backgroundColor: AppColors.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text(widget.user == null ? 'Tambah User' : 'Edit User', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassCard(
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'Nama Lengkap',
                      controller: _namaCtrl,
                      validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Username',
                      hint: 'Masukkan username',
                      controller: _usernameCtrl,
                      keyboardType: TextInputType.text,
                      prefixIcon: Icons.person_outline,
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Username harus diisi';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: widget.user == null ? 'Password' : 'Password (Kosongkan jika tidak diubah)',
                      controller: _passCtrl,
                      obscureText: true,
                      validator: (v) {
                        if (widget.user == null && (v == null || v.isEmpty)) return 'Wajib diisi untuk user baru';
                        if (v != null && v.isNotEmpty && v.length < 6) return 'Minimal 6 karakter';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Role Akses', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _role,
                          dropdownColor: AppColors.surface,
                          style: GoogleFonts.inter(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.surfaceBorder)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.surfaceBorder)),
                            filled: true,
                            fillColor: AppColors.primaryBlack,
                          ),
                          items: const [
                            DropdownMenuItem(value: 'kasir', child: Text('Kasir')),
                            DropdownMenuItem(value: 'admin', child: Text('Admin')),
                          ],
                          onChanged: (v) => setState(() => _role = v!),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGold,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isLoading ? null : _save,
                  child: _isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.primaryBlack, strokeWidth: 2))
                      : Text('SIMPAN', style: GoogleFonts.outfit(color: AppColors.primaryBlack, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
