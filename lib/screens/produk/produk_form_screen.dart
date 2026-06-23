import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/produk.dart';
import '../../providers/produk_provider.dart';
import '../../services/produk_service.dart';
import '../../widgets/custom_text_field.dart';

class ProdukFormScreen extends StatefulWidget {
  final Produk? produk;

  const ProdukFormScreen({super.key, this.produk});

  @override
  State<ProdukFormScreen> createState() => _ProdukFormScreenState();
}

class _ProdukFormScreenState extends State<ProdukFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _kodeController = TextEditingController();
  final _deskripsiController = TextEditingController();
  
  int? _selectedKategoriId;
  int? _selectedBrandId;
  String? _imagePath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.produk != null) {
      _namaController.text = widget.produk!.nama;
      _kodeController.text = widget.produk!.kode;
      _deskripsiController.text = widget.produk!.deskripsi ?? '';
      _selectedKategoriId = widget.produk!.kategori?.id;
      _selectedBrandId = widget.produk!.brand?.id;
    }
    // Always reload kategori & brand to pick up newly added entries
    Future.microtask(() {
      if (mounted) {
        context.read<ProdukProvider>().loadKategori();
        context.read<ProdukProvider>().loadBrand();
      }
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kodeController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedKategoriId == null || _selectedBrandId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kategori dan Brand harus dipilih'), backgroundColor: AppColors.error));
      return;
    }

    setState(() => _isLoading = true);

    final fields = {
      'nama': _namaController.text.trim(),
      'kode': _kodeController.text.trim(),
      'kategori_id': _selectedKategoriId.toString(),
      'brand_id': _selectedBrandId.toString(),
      'deskripsi': _deskripsiController.text.trim(),
    };

    try {
      Map<String, dynamic> res;
      if (widget.produk == null) {
        res = await ProdukService.createProduk(fields, imagePath: _imagePath);
      } else {
        res = await ProdukService.updateProduk(widget.produk!.id, fields, imagePath: _imagePath);
      }

      if (res['success'] == true) {
        if (mounted) {
          context.read<ProdukProvider>().loadProduk();
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Berhasil menyimpan produk'), backgroundColor: AppColors.success));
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
    final prov = context.watch<ProdukProvider>();

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text(widget.produk == null ? 'Tambah Produk' : 'Edit Produk', style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.surfaceBorder),
                    ),
                    child: _imagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: kIsWeb ? Image.network(_imagePath!, fit: BoxFit.cover) : Image.file(File(_imagePath!), fit: BoxFit.cover),
                          )
                        : (widget.produk?.gambarUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.file(File(widget.produk!.gambarUrl!), fit: BoxFit.cover),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, color: AppColors.textMuted, size: 32),
                                  SizedBox(height: 8),
                                  Text('Gambar', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                ],
                              )),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              CustomTextField(
                controller: _namaController,
                label: 'Nama Produk',
                hint: 'Masukkan nama produk',
                validator: (val) => val == null || val.isEmpty ? 'Nama harus diisi' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _kodeController,
                label: 'Kode Produk',
                hint: 'Masukkan kode produk unik',
                validator: (val) => val == null || val.isEmpty ? 'Kode harus diisi' : null,
              ),
              const SizedBox(height: 16),
              Text('Kategori', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedKategoriId,
                    hint: Text('Pilih Kategori', style: GoogleFonts.inter(color: AppColors.textMuted)),
                    isExpanded: true,
                    dropdownColor: AppColors.surface,
                    icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
                    style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
                    items: prov.kategoriList.map((k) => DropdownMenuItem(value: k.id, child: Text(k.nama))).toList(),
                    onChanged: (val) => setState(() => _selectedKategoriId = val),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Brand', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedBrandId,
                    hint: Text('Pilih Brand', style: GoogleFonts.inter(color: AppColors.textMuted)),
                    isExpanded: true,
                    dropdownColor: AppColors.surface,
                    icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary),
                    style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
                    items: prov.brandList.map((b) => DropdownMenuItem(value: b.id, child: Text(b.nama))).toList(),
                    onChanged: (val) => setState(() => _selectedBrandId = val),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _deskripsiController,
                label: 'Deskripsi',
                hint: 'Masukkan deskripsi produk',
                maxLines: 3,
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
