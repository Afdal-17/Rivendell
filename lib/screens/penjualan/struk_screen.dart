import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/transaksi_provider.dart';

class StrukScreen extends StatelessWidget {
  const StrukScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final transaksi = context.read<TransaksiProvider>();
    final penjualan = transaksi.lastPenjualan;
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    if (penjualan == null) {
      return Scaffold(
        backgroundColor: AppColors.primaryBlack,
        appBar: AppBar(title: const Text('Struk')),
        body: const Center(child: Text('Data struk tidak tersedia', style: TextStyle(color: AppColors.textMuted))),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Struk', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        leading: IconButton(
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          icon: const Icon(Icons.close),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 20)],
          ),
          child: Column(
            children: [
              // Header
              Text('RIVENDELL', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.black, letterSpacing: 3)),
              Text('Toko Baju', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600])),
              const SizedBox(height: 4),
              Text('━' * 30, style: TextStyle(color: Colors.grey[300], fontSize: 10)),
              const SizedBox(height: 12),

              // Invoice info
              _buildStrukRow('No. Faktur', penjualan.idFaktur),
              _buildStrukRow('Tanggal', DateFormat('dd/MM/yyyy HH:mm').format(DateTime.tryParse(penjualan.tanggalPenjualan) ?? DateTime.now())),
              _buildStrukRow('Kasir', penjualan.userNama ?? '-'),
              if (penjualan.kustomerNama != null) _buildStrukRow('Pelanggan', penjualan.kustomerNama!),
              _buildStrukRow('Pembayaran', penjualan.metodePembayaran.toUpperCase()),
              const SizedBox(height: 8),
              Text('━' * 30, style: TextStyle(color: Colors.grey[300], fontSize: 10)),
              const SizedBox(height: 8),

              // Items
              if (penjualan.barangPenjualan != null)
                ...penjualan.barangPenjualan!.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.produkNama ?? (item.ukuranProduk != null ? '${item.ukuranProduk!.ukuran} - ${item.ukuranProduk!.warna}' : 'Item'),
                          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                        ),
                        Row(
                          children: [
                            Text('  ${item.qty} x ${formatter.format(item.harga)}', style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[600])),
                            const Spacer(),
                            Text(formatter.format(item.subtotal), style: GoogleFonts.inter(fontSize: 12, color: Colors.black87)),
                          ],
                        ),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 8),
              Text('━' * 30, style: TextStyle(color: Colors.grey[300], fontSize: 10)),
              const SizedBox(height: 8),

              // Totals
              _buildStrukRow('Subtotal', formatter.format(penjualan.total)),
              if (penjualan.diskon > 0) _buildStrukRow('Diskon', '- ${formatter.format(penjualan.diskon)}', valueColor: Colors.red),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('TOTAL', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black)),
                  Text(formatter.format(penjualan.jumlahTotal), style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.black)),
                ],
              ),
              const SizedBox(height: 4),
              _buildStrukRow('Bayar', formatter.format(penjualan.jumlahPembayaran)),
              _buildStrukRow('Kembalian', formatter.format(penjualan.jumlahPerubahan), valueColor: Colors.green[700]),

              const SizedBox(height: 16),
              Text('━' * 30, style: TextStyle(color: Colors.grey[300], fontSize: 10)),
              const SizedBox(height: 12),
              Text('Terima kasih telah berbelanja!', style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500])),
              Text('RIVENDELL', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey[400])),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, border: const Border(top: BorderSide(color: AppColors.surfaceBorder, width: 0.5))),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
              icon: const Icon(Icons.check_circle_outline),
              label: Text('Selesai', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStrukRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey[600])),
          Text(value, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: valueColor ?? Colors.black87)),
        ],
      ),
    );
  }
}
