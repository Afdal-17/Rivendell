import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/produk_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/glass_card.dart';
import 'produk_form_screen.dart';
import 'ukuran_form_screen.dart';

class AnimatedProductCard extends StatefulWidget {
  final dynamic produk;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final NumberFormat formatter;
  final bool isAdmin;

  const AnimatedProductCard({
    super.key,
    required this.produk,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.formatter,
    this.isAdmin = true,
  });

  @override
  State<AnimatedProductCard> createState() => _AnimatedProductCardState();
}

class _AnimatedProductCardState extends State<AnimatedProductCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _slideAnimation = Tween<Offset>(begin: Offset.zero, end: const Offset(-0.35, 0.0)).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleSlide() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.15), // Background for delete
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Background Actions (Only for Admin)
          if (widget.isAdmin)
            Positioned.fill(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      _toggleSlide();
                      widget.onEdit();
                    },
                    child: Container(
                      width: 60,
                      color: AppColors.primaryGold.withValues(alpha: 0.2),
                      child: const Center(child: Icon(Icons.edit, color: AppColors.primaryGold)),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      _toggleSlide();
                      widget.onDelete();
                    },
                    child: Container(
                      width: 60,
                      color: AppColors.error.withValues(alpha: 0.8),
                      child: const Center(child: Icon(Icons.delete_outline, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          // Foreground Content
          SlideTransition(
            position: _slideAnimation,
            child: GestureDetector(
              onTap: widget.isAdmin ? _toggleSlide : widget.onTap,
              onLongPress: widget.onTap, // fallback for detail
              child: GlassCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: widget.produk.gambarUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.file(File(widget.produk.gambarUrl!), fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.checkroom_outlined, color: AppColors.textMuted, size: 24))),
                            )
                          : const Center(child: Icon(Icons.checkroom_outlined, color: AppColors.textMuted, size: 24)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.produk.nama, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          const SizedBox(height: 2),
                          Text('${widget.produk.kategori?.nama ?? ''} · ${widget.produk.kode}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(widget.formatter.format(widget.produk.hargaTerendah), style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primaryGold)),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: widget.produk.totalStok > 0 ? AppColors.success.withValues(alpha: 0.12) : AppColors.error.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Stok: ${widget.produk.totalStok}',
                                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, color: widget.produk.totalStok > 0 ? AppColors.success : AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.visibility_outlined, color: AppColors.textMuted, size: 20),
                      onPressed: widget.onTap,
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProdukListScreen extends StatefulWidget {
  const ProdukListScreen({super.key});

  @override
  State<ProdukListScreen> createState() => _ProdukListScreenState();
}

class _ProdukListScreenState extends State<ProdukListScreen> {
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
    final prov = context.watch<ProdukProvider>();
    final auth = context.watch<AuthProvider>();
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Produk', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => prov.setSearch(val),
              style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Cari produk atau kode...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textMuted, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () { _searchController.clear(); prov.setSearch(''); })
                    : null,
              ),
            ),
          ),

          // Filter row
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                _chip('Semua', prov.selectedKategoriId == null, () => prov.setKategoriFilter(null)),
                ...prov.kategoriList.map((k) => _chip(k.nama, prov.selectedKategoriId == k.id, () => prov.setKategoriFilter(k.id))),
              ],
            ),
          ),

          // List
          Expanded(
            child: prov.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
                : prov.produkList.isEmpty
                    ? const EmptyState(icon: Icons.checkroom_outlined, title: 'Tidak ada produk')
                    : RefreshIndicator(
                        color: AppColors.primaryGold,
                        onRefresh: () => prov.loadProduk(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: prov.produkList.length,
                          itemBuilder: (context, index) {
                            final produk = prov.produkList[index];
                            return AnimatedProductCard(
                              produk: produk,
                              formatter: formatter,
                              isAdmin: auth.isAdmin,
                              onTap: () => _showDetail(produk, auth.isAdmin),
                              onEdit: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => ProdukFormScreen(produk: produk)));
                              },
                              onDelete: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: AppColors.surface,
                                    title: Text('Hapus Produk', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
                                    content: Text('Yakin ingin menghapus ${produk.nama}?', style: GoogleFonts.inter(color: AppColors.textSecondary)),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal', style: TextStyle(color: AppColors.textMuted))),
                                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: AppColors.error))),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  final success = await prov.deleteProduk(produk.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                      content: Text(success ? 'Produk dihapus' : 'Gagal menghapus produk'),
                                      backgroundColor: success ? AppColors.success : AppColors.error,
                                    ));
                                  }
                                }
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: auth.isAdmin ? FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ProdukFormScreen()));
        },
        backgroundColor: AppColors.primaryGold,
        child: const Icon(Icons.add, color: AppColors.primaryBlack),
      ) : null,
    );
  }


  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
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

  void _showDetail(dynamic produk, bool isAdmin) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        builder: (_, scrollCtrl) => Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            controller: scrollCtrl,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.textMuted, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text(produk.nama, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text('Kode: ${produk.kode}', style: GoogleFonts.inter(fontSize: 13, color: AppColors.textMuted)),
              if (produk.deskripsi != null) ...[const SizedBox(height: 8), Text(produk.deskripsi!, style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary))],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Varian / Ukuran', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  if (isAdmin)
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(context, MaterialPageRoute(builder: (_) => UkuranFormScreen(produkId: produk.id)));
                      },
                      icon: const Icon(Icons.add, size: 16, color: AppColors.primaryGold),
                      label: Text('Tambah', style: GoogleFonts.inter(fontSize: 13, color: AppColors.primaryGold)),
                    )
                ],
              ),
              const SizedBox(height: 8),
              if (produk.ukuranProduk != null)
                ...produk.ukuranProduk!.map<Widget>((u) => GestureDetector(
                  onTap: isAdmin ? () {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => UkuranFormScreen(produkId: produk.id, ukuranProduk: u)));
                  } : null,
                  child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.surfaceBorder)),
                        child: Row(
                          children: [
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('${u.ukuran} - ${u.warna}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                              Text('SKU: ${u.sku} · Barkode: ${u.barkode}', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted)),
                            ])),
                            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text(formatter.format(u.hargaPenjualan), style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryGold)),
                              Text('Stok: ${u.stok}', style: GoogleFonts.inter(fontSize: 11, color: u.stokMenipis ? AppColors.error : AppColors.textMuted)),
                            ]),
                            if (isAdmin) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.edit, size: 16, color: AppColors.textMuted),
                            ]
                          ],
                        ),
                      ),
                )),
            ],
          ),
        ),
      ),
    );
  }
}
