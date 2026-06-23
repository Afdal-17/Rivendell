import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/glass_card.dart';
import '../master/kategori_screen.dart';
import '../master/brand_screen.dart';
import '../master/pemasok_screen.dart';
import '../master/kustomer_screen.dart';
import '../master/user_screen.dart';
import '../penjualan/riwayat_penjualan_screen.dart';
import 'metode_transaksi_screen.dart';
import '../pembelian/pembelian_screen.dart';
import '../pengeluaran/pengeluaran_screen.dart';
import '../../services/database_helper.dart';

class PengaturanAdminScreen extends StatelessWidget {
  const PengaturanAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final fotoUrl = user?.fotoProfilUrl;

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Pengaturan', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Profil Card ──────────────────────────────────────
          GlassCard(
            child: Row(children: [
              // Avatar tappable
              GestureDetector(
                onTap: () => _uploadFoto(context),
                child: Stack(
                  children: [
                    Container(
                      width: 64, height: 64,
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.primaryGold, Color(0xFFFFE898), AppColors.primaryGold],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryGold.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryBlack,
                        ),
                        padding: const EdgeInsets.all(2),
                        child: ClipOval(
                          child: fotoUrl != null
                              ? Image.file(
                                  File(fotoUrl),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => _avatarInitial(user?.nama),
                                )
                              : _avatarInitial(user?.nama),
                        ),
                      ),
                    ),
                    // Badge kamera
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                          color: AppColors.primaryGold,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primaryBlack, width: 1.5),
                        ),
                        child: const Icon(Icons.camera_alt, size: 12, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  user?.nama ?? 'Admin',
                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  user?.username ?? '',
                  style: GoogleFonts.inter(fontSize: 13, color: AppColors.textMuted),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _editProfil(context),
                  child: Text(
                    'Edit Profil →',
                    style: GoogleFonts.inter(fontSize: 12, color: AppColors.primaryGold, fontWeight: FontWeight.w600),
                  ),
                ),
              ])),
              if (auth.isLoading)
                const SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryGold),
                ),
            ]),
          ),

          const SizedBox(height: 20),

          // ── Manajemen User (Hanya Admin) ────────────────────
          if (auth.isAdmin) ...[
            Text('Administrasi', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
            const SizedBox(height: 8),
            _item(context, Icons.people_alt_outlined, 'Manajemen User',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UserScreen()))),
            const SizedBox(height: 20),
          ],

          // ── Master Data ─────────────────────────────────────
          Text('Master Data', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          _item(context, Icons.category_outlined, 'Kategori',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KategoriScreen()))),
          _item(context, Icons.label_outlined, 'Brand',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BrandScreen()))),
          _item(context, Icons.local_shipping_outlined, 'Pemasok',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PemasokScreen()))),
          _item(context, Icons.people_outlined, 'Kustomer',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KustomerScreen()))),

          const SizedBox(height: 20),

          // ── Pengaturan Toko ──────────────────────────────────
          Text('Pengaturan Toko', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          _item(context, Icons.qr_code_2_outlined, 'Metode Transaksi',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MetodeTransaksiScreen()))),

          const SizedBox(height: 20),

          // ── Transaksi ────────────────────────────────────────
          Text('Transaksi', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          _item(context, Icons.receipt_long_outlined, 'Riwayat Penjualan',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatPenjualanScreen()))),
          _item(context, Icons.shopping_bag_outlined, 'Pembelian Stok', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PembelianScreen()))),
          _item(context, Icons.money_off_outlined, 'Pengeluaran', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PengeluaranScreen()))),

          // ── Backup & Restore ─────────────────────────────────
          Text('Backup & Restore', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          _item(context, Icons.save_alt_outlined, 'Backup Database', () => _backupDb(context)),
          _item(context, Icons.settings_backup_restore, 'Restore Database', () => _restoreDb(context)),

          const SizedBox(height: 20),

          // ── Keluar ───────────────────────────────────────────
          _item(context, Icons.logout, 'Keluar', () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                backgroundColor: AppColors.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: Text('Logout', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
                content: Text('Yakin ingin keluar?', style: GoogleFonts.inter(color: AppColors.textSecondary)),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
                  ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Keluar')),
                ],
              ),
            );
            if (confirm == true && context.mounted) {
              await context.read<AuthProvider>().logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
            }
          }, color: AppColors.error),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _avatarInitial(String? nama) {
    return Center(
      child: Text(
        nama?.isNotEmpty == true ? nama![0].toUpperCase() : 'U',
        style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.primaryGold),
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: (color ?? AppColors.primaryGold).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color ?? AppColors.primaryGold, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(title,
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: color ?? AppColors.textPrimary))),
        Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
      ]),
    );
  }

  // Pilih & upload foto profil
  Future<void> _uploadFoto(BuildContext context) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (xfile == null || !context.mounted) return;

    final auth = context.read<AuthProvider>();
    final result = await auth.updateProfile(foto: xfile);
    if (!context.mounted) return;

    final ok = result['success'] == true;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? '✅ Foto profil diperbarui' : '❌ ${result['message'] ?? 'Gagal'}'),
      backgroundColor: ok ? AppColors.success : AppColors.error,
    ));
  }

  // Edit nama/username profil
  Future<void> _editProfil(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final namaCtrl = TextEditingController(text: auth.user?.nama);
    final usernameCtrl = TextEditingController(text: auth.user?.username);

    final saved = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Profil', style: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: namaCtrl,
            style: GoogleFonts.inter(color: AppColors.textPrimary),
            decoration: const InputDecoration(labelText: 'Nama', prefixIcon: Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: usernameCtrl,
            style: GoogleFonts.inter(color: AppColors.textPrimary),
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.person_outline)),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Simpan')),
        ],
      ),
    );

    if (saved == true && context.mounted) {
      final result = await auth.updateProfile(
        nama: namaCtrl.text.trim(),
        username: usernameCtrl.text.trim(),
      );
      if (!context.mounted) return;
      final ok = result['success'] == true;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? '✅ Profil diperbarui' : '❌ ${result['message'] ?? 'Gagal'}'),
        backgroundColor: ok ? AppColors.success : AppColors.error,
      ));
    }
  }

  // Backup Database
  Future<void> _backupDb(BuildContext context) async {
    try {
      final dbPath = await getDatabasesPath();
      final prefs = await SharedPreferences.getInstance();
      final dbName = prefs.getString('tenant_db');
      if (dbName == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Gagal: Tidak ada database aktif')));
        return;
      }
      
      final source = File(p.join(dbPath, dbName));
      final downloadDir = Directory('/storage/emulated/0/Download');
      if (!downloadDir.existsSync()) {
        downloadDir.createSync(recursive: true);
      }
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final backupPath = p.join(downloadDir.path, 'Backup_Rivendell_$timestamp.db');
      await source.copy(backupPath);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ Backup berhasil disimpan di folder Download:\n$backupPath'), backgroundColor: AppColors.success));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Gagal backup: $e'), backgroundColor: AppColors.error));
      }
    }
  }

  // Restore Database
  Future<void> _restoreDb(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        if (!filePath.endsWith('.db')) {
           if (context.mounted) {
             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('❌ Format file tidak valid. Pilih file .db'), backgroundColor: AppColors.error));
           }
           return;
        }

        final confirm = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text('Restore Data', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
            content: Text('Yakin ingin menimpa data toko saat ini dengan data dari file backup? Tindakan ini tidak bisa dibatalkan.', style: GoogleFonts.inter(color: AppColors.warning)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                onPressed: () => Navigator.pop(c, true), 
                child: const Text('Ya, Restore')
              ),
            ],
          ),
        );

        if (confirm == true) {
          final dbPath = await getDatabasesPath();
          final prefs = await SharedPreferences.getInstance();
          final dbName = prefs.getString('tenant_db');
          if (dbName == null) return;
          
          final target = File(p.join(dbPath, dbName));
          final source = File(filePath);
          
          // Close active DB connection before overwriting the file
          await DatabaseHelper.instance.closeDb();
          
          await source.copy(target.path);
          
          // Now clear session
          await prefs.remove('user_data');
          await prefs.remove('auth_token');
          // Keep tenant_db so user can login to restored data
          
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ Restore berhasil! Silakan login kembali.'), backgroundColor: AppColors.success));
            Navigator.pushReplacementNamed(context, '/login');
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Gagal restore: $e'), backgroundColor: AppColors.error));
      }
    }
  }
}
