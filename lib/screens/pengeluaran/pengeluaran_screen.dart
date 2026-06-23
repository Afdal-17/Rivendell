import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/pengeluaran.dart';
import '../../services/transaksi_service.dart';
import 'pengeluaran_form_screen.dart';

class PengeluaranScreen extends StatefulWidget {
  const PengeluaranScreen({Key? key}) : super(key: key);

  @override
  State<PengeluaranScreen> createState() => _PengeluaranScreenState();
}

class _PengeluaranScreenState extends State<PengeluaranScreen> {
  final _fmt = NumberFormat.currency(locale: 'id', symbol: 'Rp', decimalDigits: 0);
  bool _isLoading = false;
  List<Pengeluaran> _list = [];
  double _total = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await TransaksiService.getPengeluaranList();
    double total = 0;
    for (var d in data) {
      total += d.jumlah;
    }
    setState(() {
      _list = data;
      _total = total;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Pengeluaran', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.primaryGold),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGold,
        child: const Icon(Icons.add, color: AppColors.surface),
        onPressed: () async {
          final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const PengeluaranFormScreen()));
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
                      Text('Total Pengeluaran', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 5),
                      Text(_fmt.format(_total), style: GoogleFonts.outfit(color: AppColors.error, fontSize: 24, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Expanded(
                  child: _list.isEmpty
                      ? Center(child: Text('Belum ada data pengeluaran', style: GoogleFonts.inter(color: AppColors.textMuted)))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _list.length,
                          itemBuilder: (context, index) {
                            final item = _list[index];
                            return Card(
                              color: AppColors.surface,
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: AppColors.primaryBlack,
                                  child: Icon(Icons.money_off, color: AppColors.error),
                                ),
                                title: Text(item.judul, style: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.kategoriPengeluaran, style: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 12)),
                                    Text(item.tanggalPengeluaran, style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
                                  ],
                                ),
                                trailing: Text(_fmt.format(item.jumlah), style: GoogleFonts.outfit(color: AppColors.error, fontWeight: FontWeight.bold)),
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
