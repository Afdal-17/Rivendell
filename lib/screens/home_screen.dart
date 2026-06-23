import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/laporan_provider.dart';
import 'dashboard/dashboard_screen.dart';
import 'penjualan/kasir_screen.dart';
import 'produk/produk_list_screen.dart';
import 'laporan/laporan_screen.dart';
import 'pengaturan/pengaturan_admin_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    KasirScreen(),
    ProdukListScreen(),
    LaporanScreen(),
    PengaturanAdminScreen(),
  ];

  void _onTabChanged(int index) {
    setState(() => _currentIndex = index);
    // Auto-refresh data when switching to Dashboard or Laporan
    if (index == 0) {
      context.read<LaporanProvider>().loadDashboard();
    } else if (index == 3) {
      final lap = context.read<LaporanProvider>();
      lap.loadHarian();
      lap.loadBulanan();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.surfaceBorder, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabChanged,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.point_of_sale_outlined), activeIcon: Icon(Icons.point_of_sale), label: 'Kasir'),
            BottomNavigationBarItem(icon: Icon(Icons.checkroom_outlined), activeIcon: Icon(Icons.checkroom), label: 'Produk'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), activeIcon: Icon(Icons.bar_chart), label: 'Laporan'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Lainnya'),
          ],
        ),
      ),
    );
  }
}

