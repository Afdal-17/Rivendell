import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/metode_transaksi.dart';
import '../../providers/auth_provider.dart';
import '../../services/metode_transaksi_service.dart';
import '../../widgets/glass_card.dart';
import 'metode_transaksi_form_screen.dart';

class MetodeTransaksiScreen extends StatefulWidget {
  const MetodeTransaksiScreen({super.key});

  @override
  State<MetodeTransaksiScreen> createState() => _MetodeTransaksiScreenState();
}

class _MetodeTransaksiScreenState extends State<MetodeTransaksiScreen> {
  List<MetodeTransaksi> _list = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final data = await MetodeTransaksiService.getAll();
      if (mounted) setState(() { _list = data; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = 'Gagal memuat: $e'; _isLoading = false; });
    }
  }

  Future<void> _hapus(MetodeTransaksi item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Metode', style: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: Text(
          'Hapus "${item.nama}"? Tindakan ini tidak dapat dibatalkan.',
          style: GoogleFonts.inter(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final result = await MetodeTransaksiService.delete(item.id);
    if (!mounted) return;

    final ok = result['success'] == true;
    if (ok) _loadData();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? '✅ Metode dihapus' : '❌ ${result['message'] ?? 'Gagal'}'),
      backgroundColor: ok ? AppColors.success : AppColors.error,
    ));
  }

  Future<void> _openForm({MetodeTransaksi? item}) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MetodeTransaksiFormScreen(item: item)),
    );
    if (updated == true) _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Metode Transaksi', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: AppColors.primaryGold), onPressed: _loadData),
        ],
      ),
      floatingActionButton: auth.isAdmin ? FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primaryGold,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: Text('Tambah', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ) : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : _error != null
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline, color: AppColors.error, size: 48),
                  const SizedBox(height: 12),
                  Text(_error!, style: GoogleFonts.inter(color: AppColors.error)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _loadData, child: const Text('Coba Lagi')),
                ]))
              : _list.isEmpty
                  ? _emptyState()
                  : RefreshIndicator(
                      color: AppColors.primaryGold,
                      onRefresh: _loadData,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                        itemCount: _list.length,
                        itemBuilder: (context, i) => _buildItem(_list[i]),
                      ),
                    ),
    );
  }

  Widget _buildItem(MetodeTransaksi item) {
    final auth = context.read<AuthProvider>();
    final isAktif = item.isAktif;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        // Thumbnail QRIS atau ikon default
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: item.gambarQrisUrl != null
                ? Image.file(
                    File(item.gambarQrisUrl!),
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => _qrisIcon(item.kode),
                  )
                : _qrisIcon(item.kode),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(item.nama,
                  style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ),
            _statusBadge(isAktif),
          ]),
          const SizedBox(height: 4),
          Text(item.kode.toUpperCase(),
              style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600,
                  color: AppColors.primaryGold, letterSpacing: 1)),
          if (item.deskripsi != null && item.deskripsi!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(item.deskripsi!,
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted),
                maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ])),
        const SizedBox(width: 8),
        // Aksi
        if (auth.isAdmin)
          Column(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: AppColors.primaryGold,
              onPressed: () => _openForm(item: item),
              tooltip: 'Edit',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              color: AppColors.error,
              onPressed: () => _hapus(item),
              tooltip: 'Hapus',
            ),
          ]),
      ]),
    );
  }

  Widget _qrisIcon(String kode) {
    final map = {
      'qris': Icons.qr_code_2,
      'transfer': Icons.account_balance,
      'debit': Icons.credit_card,
      'cash': Icons.payments_outlined,
    };
    return Center(
      child: Icon(
        map[kode.toLowerCase()] ?? Icons.payment,
        color: AppColors.primaryGold,
        size: 30,
      ),
    );
  }

  Widget _statusBadge(bool aktif) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: aktif ? AppColors.success.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        aktif ? 'Aktif' : 'Nonaktif',
        style: GoogleFonts.inter(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: aktif ? AppColors.success : AppColors.error,
        ),
      ),
    );
  }

  Widget _emptyState() {
    final auth = context.read<AuthProvider>();
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 80, height: 80,
        decoration: BoxDecoration(
          color: AppColors.primaryGold.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.qr_code_2_outlined, color: AppColors.primaryGold, size: 40),
      ),
      const SizedBox(height: 16),
      Text('Belum ada metode transaksi', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      const SizedBox(height: 8),
      Text('Tambahkan metode pembayaran\nseperti Cash, Transfer, atau QRIS',
          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textMuted), textAlign: TextAlign.center),
      const SizedBox(height: 24),
      if (auth.isAdmin)
        ElevatedButton.icon(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const Text('Tambah Metode'),
        ),
    ]));
  }
}
