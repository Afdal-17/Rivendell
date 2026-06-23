import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/produk.dart';
import '../models/kategori.dart';
import '../models/brand.dart';
import '../services/produk_service.dart';

class ProdukProvider extends ChangeNotifier {
  List<Produk> _produkList = [];
  List<Kategori> _kategoriList = [];
  List<Brand> _brandList = [];
  bool _isLoading = false;
  bool _isInitializing = false;
  String? _error;

  // Filter state
  int? _selectedKategoriId;
  int? _selectedBrandId;
  String _searchQuery = '';

  List<Produk> get produkList => _produkList;
  List<Kategori> get kategoriList {
    if (_kategoriList.isNotEmpty) return _kategoriList;
    // Fallback: extract unique categories from loaded products if API fails
    final unique = <int, Kategori>{};
    for (var p in _produkList) {
      if (p.kategori != null) unique[p.kategori!.id] = p.kategori!;
    }
    return unique.values.toList();
  }
  List<Brand> get brandList => _brandList;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int? get selectedKategoriId => _selectedKategoriId;
  int? get selectedBrandId => _selectedBrandId;
  String get searchQuery => _searchQuery;

  Future<void> loadProduk() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _produkList = await ProdukService.getProdukList(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        kategoriId: _selectedKategoriId,
        brandId: _selectedBrandId,
      );
    } catch (e) {
      _error = 'Gagal memuat produk';
      debugPrint('❌ loadProduk error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadKategori() async {
    try {
      final result = await ProdukService.getKategoriList();
      _kategoriList = result;
      debugPrint('✅ loadKategori: ${result.length} kategori loaded');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ loadKategori error: $e');
    }
  }

  Future<void> loadBrand() async {
    try {
      final result = await ProdukService.getBrandList();
      _brandList = result;
      debugPrint('✅ loadBrand: ${result.length} brand loaded');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ loadBrand error: $e');
    }
  }

  Future<void> loadAll() async {
    if (_isInitializing) return;
    _isInitializing = true;
    try {
      // Load sequentially to prevent choking single-threaded dev servers
      await loadKategori();
      await loadBrand();
      await loadProduk();
    } finally {
      _isInitializing = false;
    }
  }

  void setSearch(String query) {
    _searchQuery = query;
    loadProduk();
  }

  void setKategoriFilter(int? id) {
    _selectedKategoriId = id;
    loadProduk();
  }

  void setBrandFilter(int? id) {
    _selectedBrandId = id;
    loadProduk();
  }

  void clearFilters() {
    _selectedKategoriId = null;
    _selectedBrandId = null;
    _searchQuery = '';
    loadProduk();
  }

  Future<bool> deleteProduk(int id) async {
    final result = await ProdukService.deleteProduk(id);
    if (result['success'] == true) {
      _produkList.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    }
    return false;
  }
}
