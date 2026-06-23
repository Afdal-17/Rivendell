import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/metode_transaksi.dart';
import '../../services/metode_transaksi_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaksi_provider.dart';
import '../../providers/laporan_provider.dart' as providers;
import '../../providers/produk_provider.dart';
import 'struk_screen.dart';

class PembayaranScreen extends StatefulWidget {
  const PembayaranScreen({super.key});

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  final _bayarController = TextEditingController();
  final _diskonController = TextEditingController(text: '0');
  bool _isProcessing = false;
  final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  List<MetodeTransaksi> _metodeListDB = [];

  final _metodeIcons = {
    'cash': Icons.payments_outlined,
    'transfer': Icons.account_balance_outlined,
    'qris': Icons.qr_code_2,
    'debit': Icons.credit_card_outlined,
  };

  @override
  void initState() {
    super.initState();
    _loadMetode();
  }

  Future<void> _loadMetode() async {
    final list = await MetodeTransaksiService.getAll();
    if (mounted) {
      setState(() {
        _metodeListDB = list.where((e) => e.isAktif).toList();
      });
      // If there's no cash method but we have others, let's just make sure there is a fallback
      if (_metodeListDB.isEmpty) {
         _metodeListDB.add(MetodeTransaksi(id: 0, nama: 'Cash', kode: 'cash', isAktif: true, createdAt: DateTime.now().toIso8601String()));
      }
    }
  }

  @override
  void dispose() {
    _bayarController.dispose();
    _diskonController.dispose();
    super.dispose();
  }

  void _proses() async {
    final transaksi = context.read<TransaksiProvider>();
    final auth = context.read<AuthProvider>();
    final bayar = double.tryParse(_bayarController.text) ?? 0;

    if (bayar < transaksi.total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah pembayaran kurang!'), backgroundColor: AppColors.error),
      );
      return;
    }

    if (transaksi.metodePembayaran.toLowerCase() != 'cash') {
       final metode = _metodeListDB.firstWhere((e) => e.kode == transaksi.metodePembayaran, orElse: () => MetodeTransaksi(id: 0, nama: transaksi.metodePembayaran, kode: transaksi.metodePembayaran, isAktif: true, createdAt: DateTime.now().toIso8601String()));
       final proceed = await showDialog<bool>(
         context: context,
         builder: (ctx) => _buildPaymentInstructionDialog(metode),
       );
       if (proceed != true) return;
    }

    setState(() => _isProcessing = true);
    final result = await transaksi.prosesTransaksi(auth.user!.id, bayar);
    setState(() => _isProcessing = false);

    if (result['success'] == true && mounted) {
      // Reload dashboard stats since a sale was made
      context.read<providers.LaporanProvider>().loadDashboard();
      // Reload products to update stock in UI
      context.read<ProdukProvider>().loadProduk();
      
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const StrukScreen()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Gagal'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final transaksi = context.watch<TransaksiProvider>();

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(title: Text('Pembayaran', style: GoogleFonts.outfit(fontWeight: FontWeight.w700))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(gradient: AppColors.cardGradient, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.surfaceBorder, width: 0.5)),
              child: Column(
                children: [
                  _buildRow('Subtotal', formatter.format(transaksi.subtotal)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('Diskon', style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary)),
                      const Spacer(),
                      SizedBox(
                        width: 120,
                        height: 36,
                        child: TextField(
                          controller: _diskonController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.inter(fontSize: 14, color: AppColors.primaryGold),
                          decoration: InputDecoration(
                            prefixText: 'Rp ',
                            prefixStyle: GoogleFonts.inter(fontSize: 14, color: AppColors.primaryGold),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                          onChanged: (val) => transaksi.setDiskon(double.tryParse(val) ?? 0),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.surfaceBorder, height: 24),
                  _buildRow('TOTAL', formatter.format(transaksi.total), isBold: true, valueColor: AppColors.primaryGold),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Metode Pembayaran
            Text('Metode Pembayaran', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _metodeListDB.map((m) {
                final selected = transaksi.metodePembayaran == m.kode;
                final icon = _metodeIcons[m.kode.toLowerCase()] ?? Icons.payment;
                return GestureDetector(
                  onTap: () => transaksi.setMetodePembayaran(m.kode),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primaryGold : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: selected ? AppColors.primaryGold : AppColors.surfaceBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 18, color: selected ? AppColors.primaryBlack : AppColors.textMuted),
                        const SizedBox(width: 8),
                        Text(m.nama, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: selected ? AppColors.primaryBlack : AppColors.textSecondary)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Jumlah Bayar
            Text('Jumlah Bayar', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            TextField(
              controller: _bayarController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.primaryGold),
              decoration: InputDecoration(
                prefixText: 'Rp ',
                prefixStyle: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.primaryGold),
                hintText: '0',
              ),
            ),
            const SizedBox(height: 12),

            // Quick amount buttons
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [transaksi.total, 50000, 100000, 200000, 500000].map((amount) {
                return GestureDetector(
                  onTap: () => _bayarController.text = amount.toInt().toString(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.surfaceBorder)),
                    child: Text(formatter.format(amount), style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary)),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, border: const Border(top: BorderSide(color: AppColors.surfaceBorder, width: 0.5))),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _proses,
              child: _isProcessing
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryBlack))
                  : Text('Proses Pembayaran', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: isBold ? FontWeight.w700 : FontWeight.w400, color: isBold ? AppColors.textPrimary : AppColors.textSecondary)),
        Text(value, style: GoogleFonts.outfit(fontSize: isBold ? 18 : 14, fontWeight: isBold ? FontWeight.w700 : FontWeight.w500, color: valueColor ?? AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildPaymentInstructionDialog(MetodeTransaksi metode) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Instruksi Pembayaran: ${metode.nama}', style: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (metode.deskripsi != null && metode.deskripsi!.isNotEmpty) ...[
              Text(metode.deskripsi!, style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 16),
            ],
            if (metode.gambarQris != null && File(metode.gambarQris!).existsSync()) ...[
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(metode.gambarQris!), width: 200, height: 200, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text('Pastikan pembayaran sudah diterima sebelum menyelesaikan transaksi.', style: GoogleFonts.inter(color: AppColors.warning, fontSize: 12, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal', style: TextStyle(color: AppColors.textMuted)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGold,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text('Selesai & Cetak Struk', style: GoogleFonts.outfit(color: AppColors.primaryBlack, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
