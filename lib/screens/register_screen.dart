import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';

import '../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscurePasswordConfirm = true;


  late AnimationController _animController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _register() async {
    if (!_formKey.currentState!.validate()) return;
    
    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      _namaController.text.trim(),
      _usernameController.text.trim(),
      _passwordController.text,
      _passwordConfirmController.text,
    );

    if (success && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
    } else if (mounted && auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primaryGold),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: FadeTransition(
                opacity: _fadeIn,
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Logo
                      _buildLogo(),
                      const SizedBox(height: 30),

                      Text(
                        'Buat Akun',
                        style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Daftar akun Rivendell baru',
                        style: GoogleFonts.inter(fontSize: 14, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 36),

                      CustomTextField(
                        label: 'Nama Lengkap',
                        hint: 'Masukkan nama',
                        controller: _namaController,
                        prefixIcon: Icons.person_outline,
                        validator: (val) => val == null || val.isEmpty ? 'Nama harus diisi' : null,
                      ),
                      const SizedBox(height: 18),

                      CustomTextField(
                        label: 'Username',
                        hint: 'Masukkan username',
                        controller: _usernameController,
                        keyboardType: TextInputType.text,
                        prefixIcon: Icons.person_outline,
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Username harus diisi';
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      CustomTextField(
                        label: 'Password',
                        hint: 'Masukkan password',
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        prefixIcon: Icons.lock_outlined,
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppColors.textMuted, size: 20),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Password harus diisi';
                          if (val.length < 6) return 'Password minimal 6 karakter';
                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      CustomTextField(
                        label: 'Konfirmasi Password',
                        hint: 'Ulangi password',
                        controller: _passwordConfirmController,
                        obscureText: _obscurePasswordConfirm,
                        prefixIcon: Icons.lock_reset_outlined,
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePasswordConfirm ? Icons.visibility_off : Icons.visibility, color: AppColors.textMuted, size: 20),
                          onPressed: () => setState(() => _obscurePasswordConfirm = !_obscurePasswordConfirm),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Konfirmasi harus diisi';
                          if (val != _passwordController.text) return 'Password tidak cocok';
                          return null;
                        },
                      ),
                      const SizedBox(height: 32),

                      Consumer<AuthProvider>(
                        builder: (context, auth, _) {
                          return SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: auth.isLoading ? null : _register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryGold,
                                foregroundColor: AppColors.primaryBlack,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: auth.isLoading
                                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryBlack))
                                  : Text('DAFTAR', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 1)),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Sudah punya akun? ', style: GoogleFonts.inter(color: AppColors.textMuted)),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text('Masuk', style: GoogleFonts.inter(color: AppColors.primaryGold, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primaryGold, width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              'R',
              style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.primaryGold),
            ),
          ),
        ),
      ],
    );
  }
}
