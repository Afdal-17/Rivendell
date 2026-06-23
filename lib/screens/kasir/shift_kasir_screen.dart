import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/shift_kasir_service.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/glass_card.dart';

class ShiftKasirScreen extends StatefulWidget {
  const ShiftKasirScreen({super.key});

  @override
  State<ShiftKasirScreen> createState() => _ShiftKasirScreenState();
}

class _ShiftKasirScreenState extends State<ShiftKasirScreen> {
  bool _isShiftActive = false;
  Map<String, dynamic>? _shiftData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkShift();
  }

  Future<void> _checkShift() async {
    setState(() => _isLoading = true);
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      try {
        final res = await ShiftKasirService.getShiftAktif(user.id);
        if (mounted) {
          setState(() {
            _isShiftActive = res['success'] == true && res['data'] != null;
            _shiftData = res['data'];
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _bukaShift() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final ctrl = TextEditingController(text: '0');

    final bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Buka Shift', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Masukkan kas awal (modal) di laci:', style: GoogleFonts.inter(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Kas Awal',
              controller: ctrl,
              keyboardType: TextInputType.number,
              prefixIcon: Icons.money,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Buka')),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      final kasAwal = double.tryParse(ctrl.text) ?? 0;
      final res = await ShiftKasirService.bukaShift(user.id, kasAwal);
      if (res['success'] == true) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shift berhasil dibuka'), backgroundColor: AppColors.success));
        await _checkShift();
      } else {
        setState(() => _isLoading = false);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Gagal membuka shift'), backgroundColor: AppColors.error));
      }
    }
  }

  Future<void> _tutupShift() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final ctrl = TextEditingController(text: '0');

    final bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Tutup Shift', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Masukkan kas akhir (total uang di laci):', style: GoogleFonts.inter(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Kas Akhir',
              controller: ctrl,
              keyboardType: TextInputType.number,
              prefixIcon: Icons.money,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true), 
            child: const Text('Tutup Shift', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      final kasAkhir = double.tryParse(ctrl.text) ?? 0;
      final res = await ShiftKasirService.tutupShift(user.id, kasAkhir);
      if (res['success'] == true) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shift berhasil ditutup'), backgroundColor: AppColors.success));
        await _checkShift();
      } else {
        setState(() => _isLoading = false);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Gagal menutup shift'), backgroundColor: AppColors.error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Shift Kasir', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
        : Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Status Shift', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _isShiftActive ? AppColors.success.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _isShiftActive ? AppColors.success.withValues(alpha: 0.5) : AppColors.error.withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              _isShiftActive ? 'Aktif' : 'Tutup', 
                              style: GoogleFonts.inter(color: _isShiftActive ? AppColors.success : AppColors.error, fontWeight: FontWeight.w600, fontSize: 12)
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (_isShiftActive && _shiftData != null) ...[
                        _buildInfoRow('Waktu Buka', _shiftData!['jam_buka']),
                        const SizedBox(height: 12),
                        _buildInfoRow('Kas Awal', formatter.format(double.tryParse(_shiftData!['kas_awal']?.toString() ?? '0') ?? 0)),
                        const SizedBox(height: 12),
                        _buildInfoRow('Total Transaksi', _shiftData!['total_transaksi']?.toString() ?? '0'),
                        const SizedBox(height: 12),
                        _buildInfoRow('Total Penjualan', formatter.format(double.tryParse(_shiftData!['total_penjualan']?.toString() ?? '0') ?? 0)),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _tutupShift,
                            child: Text('TUTUP SHIFT', style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ),
                      ] else ...[
                        Text('Shift Anda saat ini sedang ditutup. Anda harus membuka shift terlebih dahulu untuk dapat memproses transaksi.', 
                          style: GoogleFonts.inter(color: AppColors.textSecondary, height: 1.5)),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryGold,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _bukaShift,
                            child: Text('BUKA SHIFT', style: GoogleFonts.outfit(color: AppColors.primaryBlack, fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(color: AppColors.textMuted)),
        Text(value, style: GoogleFonts.inter(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
