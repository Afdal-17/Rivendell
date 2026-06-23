import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/laporan_provider.dart';
import '../../widgets/stat_card.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../widgets/glass_card.dart';
import '../../services/shift_kasir_service.dart';
import '../penjualan/riwayat_penjualan_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isShiftActive = false;
  Map<String, dynamic>? _shiftData;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;
      context.read<LaporanProvider>().loadDashboard();
      _checkShift();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _checkShift() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      debugPrint('⚠️ _checkShift: user is null');
      return;
    }
    
    try {
      debugPrint('🔍 _checkShift: checking shift for user ${user.id}');
      final res = await ShiftKasirService.getShiftAktif(user.id);
      debugPrint('🔍 _checkShift response: success=${res['success']}, data=${res['data']}, message=${res['message']}');
      if (mounted) {
        setState(() {
          _isShiftActive = res['success'] == true && res['data'] != null;
          _shiftData = res['data'];
        });

        if (!_isShiftActive) {
          _manageShift();
        }
      }
    } catch (e) {
      debugPrint('❌ _checkShift error: $e');
    }
  }

  void _manageShift() {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Harap login ulang')));
      return;
    }
    
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final now = DateTime.now();
    final timeFormat = DateFormat('HH:mm').format(now);
    
    String shiftStatus = 'Malam';
    if (now.hour >= 6 && now.hour < 11) {
      shiftStatus = 'Pagi';
    } else if (now.hour >= 11 && now.hour < 15) {
      shiftStatus = 'Siang';
    } else if (now.hour >= 15 && now.hour < 18) {
      shiftStatus = 'Sore';
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20, 
            right: 20, 
            top: 20, 
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Shift Kasir', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryGold.withValues(alpha: 0.5)),
                    ),
                    child: Text('$timeFormat • Shift $shiftStatus', style: GoogleFonts.inter(color: AppColors.primaryGold, fontWeight: FontWeight.w600, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isShiftActive) ...[
                Text('Status: Aktif', style: GoogleFonts.inter(color: AppColors.success, fontWeight: FontWeight.w600)),
                Text('Mulai: ${_shiftData?['jam_buka']}', style: GoogleFonts.inter(color: AppColors.textSecondary)),
                Text('Saldo Awal: ${formatter.format(double.tryParse(_shiftData?['kas_awal']?.toString() ?? '0') ?? 0)}', style: GoogleFonts.inter(color: AppColors.textSecondary)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final res = await ShiftKasirService.tutupShift(user.id, 0); // In real app, user inputs actual ending balance
                      if (res['success'] == true) {
                        _checkShift();
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shift ditutup'), backgroundColor: AppColors.success));
                      } else {
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Gagal menutup shift'), backgroundColor: AppColors.error));
                      }
                    },
                    child: const Text('TUTUP SHIFT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ] else ...[
                Text('Status: Tutup', style: GoogleFonts.inter(color: AppColors.error, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Buka shift untuk mulai mencatat transaksi.', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGold,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final res = await ShiftKasirService.bukaShift(user.id, 100000); // Default saldo awal
                      if (res['success'] == true) {
                        _checkShift();
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shift dibuka'), backgroundColor: AppColors.success));
                      } else {
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Gagal membuka shift'), backgroundColor: AppColors.error));
                      }
                    },
                    child: const Text('BUKA SHIFT', style: TextStyle(color: AppColors.primaryBlack, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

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

  Widget _avatarInitial(String? nama) {
    return Center(
      child: Text(
        nama?.isNotEmpty == true ? nama![0].toUpperCase() : 'U',
        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primaryGold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final laporan = context.watch<LaporanProvider>();
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryGold,
          onRefresh: () => context.read<LaporanProvider>().loadDashboard(),
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _uploadFoto(context),
                            child: Container(
                              width: 54,
                              height: 54,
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
                                  child: auth.user?.fotoProfilUrl != null
                                      ? Image.file(
                                          File(auth.user!.fotoProfilUrl!),
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => _avatarInitial(auth.user?.nama),
                                        )
                                      : _avatarInitial(auth.user?.nama),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('RIVENDELL', 
                                  style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primaryGold, letterSpacing: 1),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text('Halo, ${auth.user?.nama ?? 'User'} 👋', 
                                  style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => context.read<LaporanProvider>().loadDashboard(),
                            icon: const Icon(Icons.refresh, color: AppColors.primaryGold),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: auth.isAdmin ? AppColors.primaryGold.withValues(alpha: 0.2) : AppColors.info.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: auth.isAdmin ? AppColors.primaryGold.withValues(alpha: 0.5) : AppColors.info.withValues(alpha: 0.5)),
                                ),
                                child: Text(
                                  auth.isAdmin ? '👑 Admin' : '👩‍💼 Kasir',
                                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: auth.isAdmin ? AppColors.primaryGold : AppColors.info),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () async {
                                  final res = await auth.switchRole();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                      content: Text(res['message'] ?? 'Role diubah'),
                                      backgroundColor: res['success'] == true ? AppColors.success : AppColors.error,
                                    ));
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.swap_horiz, size: 14, color: AppColors.textMuted),
                                      const SizedBox(width: 4),
                                      Text('Ganti Role', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: _manageShift,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: _isShiftActive ? AppColors.success.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: _isShiftActive ? AppColors.success.withValues(alpha: 0.5) : AppColors.error.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.access_time, size: 14, color: _isShiftActive ? AppColors.success : AppColors.error),
                                  const SizedBox(width: 6),
                                  Text(_isShiftActive ? 'Shift Aktif' : 'Shift Tutup', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: _isShiftActive ? AppColors.success : AppColors.error)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Stats Grid
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: laporan.isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hari Ini', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                            const SizedBox(height: 12),
                            _buildStatsGrid(context, laporan.dashboardData?['hari_ini'], formatter),
                            const SizedBox(height: 24),
                            Text('Bulan Ini', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                            const SizedBox(height: 12),
                            _buildStatsGrid(context, laporan.dashboardData?['bulan_ini'], formatter),
                            const SizedBox(height: 24),
                            _buildStokMenipis(laporan.dashboardData?['stok_menipis'], formatter),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatPenjualanScreen()));
        },
        backgroundColor: AppColors.primaryGold,
        icon: const Icon(Icons.receipt_long, color: AppColors.primaryBlack),
        label: Text('Riwayat Penjualan', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppColors.primaryBlack)),
      ),
    );
  }

  void _showDetail(BuildContext context, String title, String value) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: GoogleFonts.outfit(color: AppColors.textPrimary)),
        content: Text(value, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryGold)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(color: AppColors.textMuted)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, Map<String, dynamic>? data, NumberFormat formatter) {
    final totalPenjualan = double.tryParse(data?['total_penjualan']?.toString() ?? '0') ?? 0;
    final totalLaba = double.tryParse(data?['total_laba']?.toString() ?? '0') ?? 0;
    final jumlahTransaksi = data?['jumlah_transaksi'] ?? 0;

    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 0.75,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        StatCard(title: 'Total Penjualan', value: formatter.format(totalPenjualan), icon: Icons.trending_up, iconColor: AppColors.primaryGold, onTap: () => _showDetail(context, 'Total Penjualan', formatter.format(totalPenjualan))),
        StatCard(title: 'Total Laba', value: formatter.format(totalLaba), icon: Icons.account_balance_wallet, iconColor: AppColors.success, onTap: () => _showDetail(context, 'Total Laba', formatter.format(totalLaba))),
        StatCard(title: 'Transaksi', value: '$jumlahTransaksi', icon: Icons.receipt_long, iconColor: AppColors.info, onTap: () => _showDetail(context, 'Transaksi', '$jumlahTransaksi')),
        StatCard(title: 'Omset', value: jumlahTransaksi > 0 ? formatter.format(totalPenjualan / jumlahTransaksi) : 'Rp 0', icon: Icons.analytics, iconColor: AppColors.warning, onTap: () => _showDetail(context, 'Omset per Transaksi', jumlahTransaksi > 0 ? formatter.format(totalPenjualan / jumlahTransaksi) : 'Rp 0')),
      ],
    );
  }

  Widget _buildStokMenipis(List<dynamic>? stokMenipis, NumberFormat formatter) {
    if (stokMenipis == null || stokMenipis.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.warning_amber, color: AppColors.warning, size: 20),
            const SizedBox(width: 8),
            Text('Stok Menipis', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.warning)),
            const Spacer(),
            Text('${stokMenipis.length} item', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
          ],
        ),
        const SizedBox(height: 12),
        ...stokMenipis.take(5).map((item) {
          // Support both flat SQLite fields and nested JSON
          final nama = item['produk_nama'] ?? (item['produk'] is Map ? item['produk']['nama'] : null) ?? 'Produk';
          final ukuran = item['ukuran'] ?? '';
          final warna = item['warna'] ?? '';
          final stok = item['stok'] ?? 0;
          return GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.inventory_2_outlined, color: AppColors.warning, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(nama, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      Text('$ukuran · $warna', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.error.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                  child: Text('Sisa: $stok', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.error)),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
