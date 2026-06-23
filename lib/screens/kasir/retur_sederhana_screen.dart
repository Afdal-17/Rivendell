import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/glass_card.dart';

class ReturSederhanaScreen extends StatefulWidget {
  const ReturSederhanaScreen({super.key});

  @override
  State<ReturSederhanaScreen> createState() => _ReturSederhanaScreenState();
}

class _ReturSederhanaScreenState extends State<ReturSederhanaScreen> {
  final _searchCtrl = TextEditingController();
  bool _isSearching = false;
  Map<String, dynamic>? _transaction;

  Future<void> _search() async {
    if (_searchCtrl.text.isEmpty) return;
    setState(() => _isSearching = true);
    
    // Simulate searching transaction by receipt number
    await Future.delayed(const Duration(seconds: 1));
    
    setState(() {
      _isSearching = false;
      // Mock data for demo since full retur logic is complex
      _transaction = {
        'no_nota': _searchCtrl.text,
        'tanggal': '2026-05-26 10:30',
        'kustomer': 'Pelanggan Umum',
        'items': [
          {'nama': 'Kaos Polos Hitam', 'ukuran': 'L', 'qty': 2, 'harga': 50000},
          {'nama': 'Kemeja Flannel', 'ukuran': 'M', 'qty': 1, 'harga': 120000},
        ],
        'total': 220000,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Retur Sederhana', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cari Transaksi', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: '',
                    hint: 'Masukkan No Nota (Misal: PJ-260526-001)',
                    controller: _searchCtrl,
                    prefixIcon: Icons.receipt_long,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGold,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isSearching ? null : _search,
                  child: _isSearching
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.primaryBlack, strokeWidth: 2))
                      : const Icon(Icons.search, color: AppColors.primaryBlack),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_transaction != null) ...[
              Text('Hasil Pencarian', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('No. ${_transaction!['no_nota']}', style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        Text(_transaction!['tanggal'], style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                    const Divider(color: AppColors.surfaceBorder, height: 24),
                    ...(_transaction!['items'] as List).map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item['nama'], style: GoogleFonts.inter(color: AppColors.textPrimary)),
                                  Text('Ukuran: ${item['ukuran']} | Qty: ${item['qty']}', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.error.withValues(alpha: 0.1),
                                foregroundColor: AppColors.error,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 0,
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fitur retur lengkap akan segera tersedia')));
                              },
                              child: const Text('Retur Item'),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ] else if (_searchCtrl.text.isNotEmpty && !_isSearching) ...[
              const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('Transaksi tidak ditemukan'))),
            ],
          ],
        ),
      ),
    );
  }
}
