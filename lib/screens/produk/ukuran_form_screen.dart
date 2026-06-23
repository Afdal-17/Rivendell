import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/ukuran_produk.dart';
import '../../providers/produk_provider.dart';
import '../../services/produk_service.dart';
import '../../widgets/custom_text_field.dart';

class UkuranFormScreen extends StatefulWidget {
  final int produkId;
  final UkuranProduk? ukuranProduk;

  const UkuranFormScreen({super.key, required this.produkId, this.ukuranProduk});

  @override
  State<UkuranFormScreen> createState() => _UkuranFormScreenState();
}

class _UkuranFormScreenState extends State<UkuranFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ukuranController = TextEditingController();
  final _warnaController = TextEditingController();
  final _skuController = TextEditingController();
  final _barkodeController = TextEditingController();
  final _hargaBeliController = TextEditingController();
  final _hargaJualController = TextEditingController();
  final _stokController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.ukuranProduk != null) {
      _ukuranController.text = widget.ukuranProduk!.ukuran;
      _warnaController.text = widget.ukuranProduk!.warna;
      _skuController.text = widget.ukuranProduk!.sku;
      _barkodeController.text = widget.ukuranProduk!.barkode;
      _hargaBeliController.text = widget.ukuranProduk!.hargaPembelian.toString();
      _hargaJualController.text = widget.ukuranProduk!.hargaPenjualan.toString();
      _stokController.text = widget.ukuranProduk!.stok.toString();
    } else {
      _hargaBeliController.text = '0';
      _hargaJualController.text = '0';
      _stokController.text = '0';
    }
  }

  @override
  void dispose() {
    _ukuranController.dispose();
    _warnaController.dispose();
    _skuController.dispose();
    _barkodeController.dispose();
    _hargaBeliController.dispose();
    _hargaJualController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      'produk_id': widget.produkId,
      'ukuran': _ukuranController.text.trim(),
      'warna': _warnaController.text.trim(),
      'sku': _skuController.text.trim(),
      'barkode': _barkodeController.text.trim(),
      'harga_pembelian': double.tryParse(_hargaBeliController.text.trim()) ?? 0,
      'harga_penjualan': double.tryParse(_hargaJualController.text.trim()) ?? 0,
      'stok': int.tryParse(_stokController.text.trim()) ?? 0,
    };

    try {
      Map<String, dynamic> res;
      if (widget.ukuranProduk == null) {
        res = await ProdukService.createUkuranProduk(data);
      } else {
        res = await ProdukService.updateUkuranProduk(widget.ukuranProduk!.id, data);
      }

      if (res['success'] == true) {
        if (mounted) {
          context.read<ProdukProvider>().loadProduk(); // Refresh produk list to get updated variants
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berhasil menyimpan ukuran'), backgroundColor: AppColors.success));
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Terjadi kesalahan'), backgroundColor: AppColors.error));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text(widget.ukuranProduk == null ? 'Tambah Varian/Ukuran' : 'Edit Varian/Ukuran', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _ukuranController,
                      label: 'Ukuran',
                      hint: 'S, M, L, XL...',
                      validator: (val) => val == null || val.isEmpty ? 'Isi ukuran' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _warnaController,
                      label: 'Warna',
                      hint: 'Merah, Hitam...',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _skuController,
                      label: 'SKU',
                      hint: 'Kode unik varian',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _barkodeController,
                      label: 'Barkode',
                      hint: 'Scan / input',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _hargaBeliController,
                      label: 'Harga Beli',
                      hint: '0',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _hargaJualController,
                      label: 'Harga Jual',
                      hint: '0',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _stokController,
                label: 'Stok',
                hint: 'Jumlah stok',
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.isEmpty ? 'Isi stok' : null,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGold,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.primaryBlack, strokeWidth: 2))
                      : Text('SIMPAN', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primaryBlack, letterSpacing: 1)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
