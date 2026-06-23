import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/produk_provider.dart';
import '../../providers/transaksi_provider.dart';
import '../../widgets/produk_card.dart';
import '../../widgets/empty_state.dart';
import 'keranjang_screen.dart';

class KasirScreen extends StatefulWidget {
  const KasirScreen({super.key});

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() { if (mounted) context.read<ProdukProvider>().loadAll(); });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final produkProv = context.watch<ProdukProvider>();
    final transaksiProv = context.watch<TransaksiProvider>();

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Kasir', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        actions: [
          // Cart button with badge
          Stack(
            children: [
              IconButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KeranjangScreen())),
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
              if (transaksiProv.totalItems > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                    child: Text('${transaksiProv.totalItems}', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => produkProv.setSearch(val),
              style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textMuted, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchController.clear(); produkProv.setSearch(''); })
                    : null,
              ),
            ),
          ),

          // Category chips
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                _buildChip('Semua', produkProv.selectedKategoriId == null, () => produkProv.setKategoriFilter(null)),
                ...produkProv.kategoriList.map((k) => _buildChip(k.nama, produkProv.selectedKategoriId == k.id, () => produkProv.setKategoriFilter(k.id))),
              ],
            ),
          ),

          // Product grid
          Expanded(
            child: produkProv.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
                : produkProv.produkList.isEmpty
                    ? const EmptyState(icon: Icons.checkroom_outlined, title: 'Produk tidak ditemukan')
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 12),
                        itemCount: produkProv.produkList.length,
                        itemBuilder: (context, index) {
                          final produk = produkProv.produkList[index];
                          return ProdukCard(
                            produk: produk,
                            onTap: () => _showUkuranSheet(produk),
                            onAddToCart: produk.ukuranProduk != null && produk.ukuranProduk!.isNotEmpty
                                ? () => _showUkuranSheet(produk)
                                : null,
                          );
                        },
                      ),
          ),
        ],
      ),

      // Floating cart summary
      bottomNavigationBar: transaksiProv.totalItems > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: const Border(top: BorderSide(color: AppColors.surfaceBorder, width: 0.5)),
              ),
              child: SafeArea(
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KeranjangScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(color: AppColors.primaryGold, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.primaryBlack.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                          child: Text('${transaksiProv.totalItems}', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primaryBlack)),
                        ),
                        const SizedBox(width: 12),
                        Text('Lihat Keranjang', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.primaryBlack)),
                        const Spacer(),
                        Text(NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(transaksiProv.subtotal),
                            style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primaryBlack)),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildChip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryGold : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? AppColors.primaryGold : AppColors.surfaceBorder),
          ),
          child: Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: selected ? AppColors.primaryBlack : AppColors.textSecondary)),
        ),
      ),
    );
  }

  void _showUkuranSheet(dynamic produk) {
    if (produk.ukuranProduk == null || produk.ukuranProduk!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produk ini belum memiliki ukuran'), backgroundColor: AppColors.warning),
      );
      return;
    }
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.textMuted, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text(produk.nama, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text('Pilih ukuran & warna', style: GoogleFonts.inter(fontSize: 13, color: AppColors.textMuted)),
              const SizedBox(height: 16),
              ...produk.ukuranProduk!.map<Widget>((ukuran) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: ListTile(
                    title: Text('${ukuran.ukuran} - ${ukuran.warna}', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                    subtitle: Text('Stok: ${ukuran.stok}  |  ${formatter.format(ukuran.hargaPenjualan)}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
                    trailing: ukuran.stok > 0
                        ? GestureDetector(
                            onTap: () {
                              context.read<TransaksiProvider>().addToCart(ukuran, produk.nama, gambarUrl: produk.gambarUrl);
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${produk.nama} (${ukuran.ukuran}) ditambahkan'), backgroundColor: AppColors.success, duration: const Duration(seconds: 1)),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: AppColors.primaryGold, borderRadius: BorderRadius.circular(8)),
                              child: const Icon(Icons.add, size: 18, color: AppColors.primaryBlack),
                            ),
                          )
                        : Text('Habis', style: GoogleFonts.inter(fontSize: 12, color: AppColors.error)),
                  ),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
