import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/laporan_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/glass_card.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});
  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      if (!mounted) return;
      context.read<LaporanProvider>().loadHarian();
      context.read<LaporanProvider>().loadBulanan();
    });
  }

  @override
  void dispose() { _tabController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text('Laporan', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        bottom: TabBar(controller: _tabController, indicatorColor: AppColors.primaryGold, labelColor: AppColors.primaryGold, unselectedLabelColor: AppColors.textMuted, tabs: const [Tab(text: 'Harian'), Tab(text: 'Bulanan')]),
      ),
      body: TabBarView(controller: _tabController, children: [_harian(fmt), _bulanan(fmt)]),
    );
  }

  Widget _harian(NumberFormat fmt) {
    final lap = context.watch<LaporanProvider>();
    final d = lap.harianData;
    return RefreshIndicator(
      color: AppColors.primaryGold,
      onRefresh: () => lap.loadHarian(tanggal: DateFormat('yyyy-MM-dd').format(_selectedDate)),
      child: SingleChildScrollView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GlassCard(onTap: () async {
          final p = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime(2024), lastDate: DateTime.now(), builder: (c, ch) => Theme(data: Theme.of(c).copyWith(colorScheme: const ColorScheme.dark(primary: AppColors.primaryGold, surface: AppColors.surface)), child: ch!));
          if (p != null) { setState(() => _selectedDate = p); lap.loadHarian(tanggal: DateFormat('yyyy-MM-dd').format(p)); }
        }, child: Row(children: [const Icon(Icons.calendar_today, color: AppColors.primaryGold, size: 20), const SizedBox(width: 12), Text(DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate), style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary)), const Spacer(), const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20)])),
        if (lap.isLoading) const Padding(padding: EdgeInsets.only(top: 40), child: Center(child: CircularProgressIndicator(color: AppColors.primaryGold)))
        else if (d != null) ...[
          const SizedBox(height: 8),
          GridView.count(crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: [
            StatCard(title: 'Penjualan', value: fmt.format(_d(d['total_penjualan'])), icon: Icons.trending_up, iconColor: AppColors.primaryGold, onTap: () => _showDetail(context, 'Penjualan Harian', fmt.format(_d(d['total_penjualan'])))),
            StatCard(title: 'Laba Kotor', value: fmt.format(_d(d['total_laba_kotor'])), icon: Icons.account_balance_wallet, iconColor: AppColors.success, onTap: () => _showDetail(context, 'Laba Kotor Harian', fmt.format(_d(d['total_laba_kotor'])))),
            StatCard(title: 'Pengeluaran', value: fmt.format(_d(d['total_pengeluaran'])), icon: Icons.money_off, iconColor: AppColors.error, onTap: () => _showDetail(context, 'Pengeluaran Harian', fmt.format(_d(d['total_pengeluaran'])))),
            StatCard(title: 'Laba Bersih', value: fmt.format(_d(d['laba_bersih'])), icon: Icons.savings, iconColor: AppColors.info, onTap: () => _showDetail(context, 'Laba Bersih Harian', fmt.format(_d(d['laba_bersih'])))),
          ]),
          const SizedBox(height: 8),
          Text('${d['jumlah_transaksi'] ?? 0} transaksi', style: GoogleFonts.inter(fontSize: 13, color: AppColors.textMuted)),
        ],
      ])),
    );
  }

  Widget _bulanan(NumberFormat fmt) {
    final lap = context.watch<LaporanProvider>();
    final d = lap.bulananData;
    final mn = ['','Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'];
    return RefreshIndicator(
      color: AppColors.primaryGold,
      onRefresh: () => lap.loadBulanan(bulan: _selectedMonth, tahun: _selectedYear),
      child: SingleChildScrollView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GlassCard(child: Row(children: [
          IconButton(icon: const Icon(Icons.chevron_left, color: AppColors.primaryGold), onPressed: () { setState(() { if (_selectedMonth==1){_selectedMonth=12;_selectedYear--;} else { _selectedMonth--; } }); lap.loadBulanan(bulan: _selectedMonth, tahun: _selectedYear); }),
          Expanded(child: Center(child: Text('${mn[_selectedMonth]} $_selectedYear', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)))),
          IconButton(icon: const Icon(Icons.chevron_right, color: AppColors.primaryGold), onPressed: () { setState(() { if (_selectedMonth==12){_selectedMonth=1;_selectedYear++;} else { _selectedMonth++; } }); lap.loadBulanan(bulan: _selectedMonth, tahun: _selectedYear); }),
        ])),
        if (lap.isLoading) const Padding(padding: EdgeInsets.only(top: 40), child: Center(child: CircularProgressIndicator(color: AppColors.primaryGold)))
        else if (d != null) ...[
          const SizedBox(height: 8),
          GridView.count(crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 12, mainAxisSpacing: 12, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: [
            StatCard(title: 'Penjualan', value: fmt.format(_d(d['total_penjualan'])), icon: Icons.trending_up, iconColor: AppColors.primaryGold, onTap: () => _showDetail(context, 'Penjualan Bulanan', fmt.format(_d(d['total_penjualan'])))),
            StatCard(title: 'Laba Bersih', value: fmt.format(_d(d['laba_bersih'])), icon: Icons.savings, iconColor: AppColors.success, onTap: () => _showDetail(context, 'Laba Bersih Bulanan', fmt.format(_d(d['laba_bersih'])))),
            StatCard(title: 'Pembelian', value: fmt.format(_d(d['total_pembelian'])), icon: Icons.shopping_bag, iconColor: AppColors.warning, onTap: () => _showDetail(context, 'Pembelian Bulanan', fmt.format(_d(d['total_pembelian'])))),
            StatCard(title: 'Transaksi', value: '${d['jumlah_transaksi']??0}', icon: Icons.receipt_long, iconColor: AppColors.info, onTap: () => _showDetail(context, 'Total Transaksi', '${d['jumlah_transaksi']??0}')),
          ]),
          if (d['per_hari'] != null && (d['per_hari'] as List).isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Detail Per Hari', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 12),
            ...(d['per_hari'] as List).map((h) => GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Expanded(child: Text(h['tanggal'] ?? '', style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary))),
                Text(fmt.format(_d(h['total'])), style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(width: 12),
                Text('${h['transaksi']??0} trx', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted)),
              ]),
            )),
          ],
        ],
      ])),
    );
  }

  double _d(dynamic v) => double.tryParse(v?.toString() ?? '0') ?? 0;

  void _showDetail(BuildContext context, String title, String value) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: GoogleFonts.outfit(color: AppColors.textPrimary)),
        content: Text(value, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryGold)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(color: AppColors.textMuted)),
          ),
        ],
      ),
    );
  }
}
