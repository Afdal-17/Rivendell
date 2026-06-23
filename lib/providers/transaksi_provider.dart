import 'package:flutter/material.dart';
import '../models/penjualan.dart';
import '../models/ukuran_produk.dart';
import '../services/transaksi_service.dart';

class TransaksiProvider extends ChangeNotifier {
  // ── Cart ──
  final List<CartItem> _cartItems = [];
  int? _selectedKustomerId;
  String? _selectedKustomerNama;
  double _diskon = 0;
  String _metodePembayaran = 'cash';

  // ── Penjualan History ──
  List<Penjualan> _penjualanList = [];
  bool _isLoading = false;
  Penjualan? _lastPenjualan;

  List<CartItem> get cartItems => _cartItems;
  int? get selectedKustomerId => _selectedKustomerId;
  String? get selectedKustomerNama => _selectedKustomerNama;
  double get diskon => _diskon;
  String get metodePembayaran => _metodePembayaran;
  List<Penjualan> get penjualanList => _penjualanList;
  bool get isLoading => _isLoading;
  Penjualan? get lastPenjualan => _lastPenjualan;

  double get subtotal => _cartItems.fold(0, (sum, item) => sum + item.subtotal);
  double get total => subtotal - _diskon;
  int get totalItems => _cartItems.fold(0, (sum, item) => sum + item.qty);

  void addToCart(UkuranProduk ukuran, String produkNama, {String? gambarUrl}) {
    final existing = _cartItems.indexWhere((item) => item.ukuranProduk.id == ukuran.id);
    if (existing >= 0) {
      if (_cartItems[existing].qty < ukuran.stok) {
        _cartItems[existing].qty++;
      }
    } else {
      _cartItems.add(CartItem(ukuranProduk: ukuran, produkNama: produkNama, gambarUrl: gambarUrl));
    }
    notifyListeners();
  }

  void removeFromCart(int ukuranProdukId) {
    _cartItems.removeWhere((item) => item.ukuranProduk.id == ukuranProdukId);
    notifyListeners();
  }

  void updateQty(int ukuranProdukId, int qty) {
    final index = _cartItems.indexWhere((item) => item.ukuranProduk.id == ukuranProdukId);
    if (index >= 0) {
      if (qty <= 0) {
        _cartItems.removeAt(index);
      } else if (qty <= _cartItems[index].ukuranProduk.stok) {
        _cartItems[index].qty = qty;
      }
    }
    notifyListeners();
  }

  void setKustomer(int? id, String? nama) {
    _selectedKustomerId = id;
    _selectedKustomerNama = nama;
    notifyListeners();
  }

  void setDiskon(double diskon) {
    _diskon = diskon;
    notifyListeners();
  }

  void setMetodePembayaran(String metode) {
    _metodePembayaran = metode;
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    _selectedKustomerId = null;
    _selectedKustomerNama = null;
    _diskon = 0;
    _metodePembayaran = 'cash';
    notifyListeners();
  }

  Future<Map<String, dynamic>> prosesTransaksi(int userId, double jumlahPembayaran) async {
    final barang = _cartItems.map((item) => <String, dynamic>{
      'ukuran_produk_id': item.ukuranProduk.id,
      'qty': item.qty,
    }).toList();

    final result = await TransaksiService.createPenjualan(
      userId: userId,
      kustomerId: _selectedKustomerId,
      diskon: _diskon,
      metodePembayaran: _metodePembayaran,
      jumlahPembayaran: jumlahPembayaran,
      tanggalPenjualan: DateTime.now().toIso8601String(),
      barang: barang,
    );

    if (result['success'] == true && result['data'] != null) {
      if (result['offline'] == true) {
        // Construct dummy Penjualan from cart items for receipt
        final List<BarangPenjualan> barangTerjual = [];
        for (var item in _cartItems) {
          barangTerjual.add(BarangPenjualan(
            id: 0,
            penjualanId: 0,
            ukuranProdukId: item.ukuranProduk.id,
            qty: item.qty,
            harga: item.ukuranProduk.hargaPenjualan,
            subtotal: item.subtotal,
            ukuranProduk: item.ukuranProduk,
            produkNama: item.produkNama,
          ));
        }

        _lastPenjualan = Penjualan(
          id: 0,
          idFaktur: result['data']['id_faktur'],
          userId: userId,
          kustomerId: _selectedKustomerId,
          kustomerNama: _selectedKustomerNama,
          total: subtotal,
          diskon: _diskon,
          jumlahTotal: total,
          metodePembayaran: _metodePembayaran,
          jumlahPembayaran: jumlahPembayaran,
          jumlahPerubahan: jumlahPembayaran - total,
          status: 'offline (pending sync)',
          totalModal: 0,
          totalLaba: 0,
          tanggalPenjualan: DateTime.now().toIso8601String(),
          barangPenjualan: barangTerjual,
        );
      } else {
        _lastPenjualan = Penjualan.fromJson(result['data']);
      }
      clearCart();
    }

    return result;
  }

  Future<void> loadPenjualan() async {
    _isLoading = true;
    notifyListeners();
    _penjualanList = await TransaksiService.getPenjualanList();
    _isLoading = false;
    notifyListeners();
  }
}
