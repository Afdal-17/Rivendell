import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../config/theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/produk_provider.dart';
import '../../../models/kategori.dart';
import '../../../services/produk_service.dart';
import '../../../widgets/glass_card.dart';
import 'kategori_form_screen.dart';

class KategoriScreen extends StatefulWidget {
  const KategoriScreen({super.key});

  @override
  State<KategoriScreen> createState() => _KategoriScreenState();
}

class _KategoriScreenState extends State<KategoriScreen> {
  List<Kategori> _kategoriList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await ProdukService.getKategoriList();
      setState(() => _kategoriList = data);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _deleteData(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Hapus', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
        content: Text('Yakin ingin menghapus kategori ini?', style: GoogleFonts.inter(color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final res = await ProdukService.deleteKategori(id);
      if (res['success'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kategori dihapus')));
        _loadData();
        if (mounted) context.read<ProdukProvider>().loadKategori();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Kategori', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        actions: [
          if (auth.isAdmin)
            IconButton(
              icon: const Icon(Icons.add, color: AppColors.primaryGold),
              onPressed: () async {
                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const KategoriFormScreen()));
                if (result == true) {
                  _loadData();
                  if (mounted) context.read<ProdukProvider>().loadKategori();
                }
              },
            )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : RefreshIndicator(
              color: AppColors.primaryGold,
              onRefresh: _loadData,
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _kategoriList.length,
                itemBuilder: (context, index) {
                  final item = _kategoriList[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primaryGold.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.category_outlined, color: AppColors.primaryGold),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.nama, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                if (item.deskripsi != null && item.deskripsi!.isNotEmpty)
                                  Text(item.deskripsi!, style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                          if (auth.isAdmin) ...[
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppColors.info, size: 20),
                              onPressed: () async {
                                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => KategoriFormScreen(kategori: item)));
                                if (result == true) {
                                  _loadData();
                                  if (mounted) context.read<ProdukProvider>().loadKategori();
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                              onPressed: () => _deleteData(item.id),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
