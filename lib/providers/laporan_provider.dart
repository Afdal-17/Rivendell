import 'package:flutter/material.dart';
import '../services/laporan_service.dart';

class LaporanProvider extends ChangeNotifier {
  Map<String, dynamic>? _dashboardData;
  Map<String, dynamic>? _harianData;
  Map<String, dynamic>? _bulananData;
  bool _isLoading = false;

  Map<String, dynamic>? get dashboardData => _dashboardData;
  Map<String, dynamic>? get harianData => _harianData;
  Map<String, dynamic>? get bulananData => _bulananData;
  bool get isLoading => _isLoading;

  Future<void> loadDashboard() async {
    _isLoading = true;
    notifyListeners();
    final result = await LaporanService.getDashboard();
    if (result['success'] == true) {
      _dashboardData = result['data'];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadHarian({String? tanggal}) async {
    _isLoading = true;
    notifyListeners();
    final result = await LaporanService.getHarian(tanggal: tanggal);
    if (result['success'] == true) {
      _harianData = result['data'];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadBulanan({int? bulan, int? tahun}) async {
    _isLoading = true;
    notifyListeners();
    final result = await LaporanService.getBulanan(bulan: bulan, tahun: tahun);
    if (result['success'] == true) {
      _bulananData = result['data'];
    }
    _isLoading = false;
    notifyListeners();
  }
}
