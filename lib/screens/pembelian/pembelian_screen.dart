import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/pembelian.dart';
import '../../providers/produk_provider.dart';
import '../../services/transaksi_service.dart';
import 'pembelian_form_screen.dart';

class PembelianScreen extends StatefulWidget {
  const PembelianScreen({Key? key}) : super(key: key);

  @override
  State<PembelianScreen> createState() => _PembelianScreenState();
}

class _PembelianScreenState extends State<PembelianScreen> {
  final _fmt = NumberFormat.currency(locale: 'id', symbol: 'Rp', decimalDigits: 0);
  bool _isLoading = false;
  List<Pembelian> _list = [];
  double _total = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await TransaksiService.getPembelianList();
    double total = 0;
    for (var d in data) {
      if (d.status == 'selesai') {
        total += d.totalBayar;
      }
    }
    setState(() {
      _list = data;
      _total = total;
      _isLoading = false;
    });
    
    if (mounted) {
      context.read<ProdukProvider>().loadProduk();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Pembelian Stok', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.primaryGold),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGold,
        child: const Icon(Icons.add, color: AppColors.surface),
        onPressed: () async {
          final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const PembelianFormScreen()));
          if (res == true) _loadData();
        },
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: AppColors.surface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Pembelian Selesai', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 5),
                      Text(_fmt.format(_total), style: GoogleFonts.outfit(color: AppColors.warning, fontSize: 24, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Expanded(
                  child: _list.isEmpty
                      ? Center(child: Text('Belum ada riwayat pembelian', style: GoogleFonts.inter(color: AppColors.textMuted)))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _list.length,
                          itemBuilder: (context, index) {
                            final item = _list[index];
                            final isSelesai = item.status == 'selesai';
                            return Card(
                              color: AppColors.surface,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: AppColors.primaryBlack,
                                  child: Icon(Icons.shopping_bag, color: AppColors.warning),
                                ),
                                title: Text(item.noPembelian, style: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.pemasokNama ?? 'Pemasok Umum', style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13)),
                                    Text(item.tanggalPembelian, style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isSelesai ? AppColors.success.withOpacity(0.1) : AppColors.warning.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        item.status.toUpperCase(),
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          color: isSelesai ? AppColors.success : AppColors.warning,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Text(_fmt.format(item.totalBayar), style: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
