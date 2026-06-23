import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/transaksi_provider.dart';
import 'pembayaran_screen.dart';

class KeranjangScreen extends StatelessWidget {
  const KeranjangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final transaksi = context.watch<TransaksiProvider>();
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Keranjang', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        actions: [
          if (transaksi.cartItems.isNotEmpty)
            TextButton(
              onPressed: () { transaksi.clearCart(); Navigator.pop(context); },
              child: Text('Hapus Semua', style: GoogleFonts.inter(fontSize: 12, color: AppColors.error)),
            ),
        ],
      ),
      body: transaksi.cartItems.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  Text('Keranjang kosong', style: GoogleFonts.outfit(fontSize: 18, color: AppColors.textSecondary)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: transaksi.cartItems.length,
              itemBuilder: (context, index) {
                final item = transaksi.cartItems[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradient,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      // Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.produkNama, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                            const SizedBox(height: 2),
                            Text('${item.ukuranProduk.ukuran} · ${item.ukuranProduk.warna}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
                            const SizedBox(height: 6),
                            Text(formatter.format(item.ukuranProduk.hargaPenjualan), style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primaryGold)),
                          ],
                        ),
                      ),
                      // Quantity controls
                      Column(
                        children: [
                          Row(
                            children: [
                              _buildQtyBtn(Icons.remove, () => transaksi.updateQty(item.ukuranProduk.id, item.qty - 1)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: Text('${item.qty}', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                              ),
                              _buildQtyBtn(Icons.add, () => transaksi.updateQty(item.ukuranProduk.id, item.qty + 1)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(formatter.format(item.subtotal), style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: transaksi.cartItems.isNotEmpty
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: const Border(top: BorderSide(color: AppColors.surfaceBorder, width: 0.5)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total (${transaksi.totalItems} item)', style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary)),
                        Text(formatter.format(transaksi.subtotal), style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primaryGold)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PembayaranScreen())),
                        child: Text('Lanjut Pembayaran', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.surfaceBorder)),
        child: Icon(icon, size: 16, color: AppColors.textPrimary),
      ),
    );
  }
}
