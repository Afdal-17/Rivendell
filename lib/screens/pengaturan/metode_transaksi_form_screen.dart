import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../config/theme.dart';
import '../../models/metode_transaksi.dart';
import '../../services/metode_transaksi_service.dart';
import '../../widgets/glass_card.dart';

class MetodeTransaksiFormScreen extends StatefulWidget {
  final MetodeTransaksi? item; // null = tambah baru, non-null = edit

  const MetodeTransaksiFormScreen({super.key, this.item});

  @override
  State<MetodeTransaksiFormScreen> createState() => _MetodeTransaksiFormScreenState();
}

class _MetodeTransaksiFormScreenState extends State<MetodeTransaksiFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _kodeCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  bool _isAktif = true;
  bool _isLoading = false;

  XFile? _selectedImage;
  Uint8List? _selectedImageBytes; // bytes untuk preview web-safe
  String? _existingImageUrl; // URL gambar lama dari server

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _namaCtrl.text = widget.item!.nama;
      _kodeCtrl.text = widget.item!.kode;
      _deskripsiCtrl.text = widget.item!.deskripsi ?? '';
      _isAktif = widget.item!.isAktif;
      _existingImageUrl = widget.item!.gambarQrisUrl;
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _kodeCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (xfile != null) {
      final bytes = await xfile.readAsBytes();
      setState(() {
        _selectedImage = xfile;
        _selectedImageBytes = bytes;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    Map<String, dynamic> result;
    if (_isEdit) {
      result = await MetodeTransaksiService.update(
        id: widget.item!.id,
        nama: _namaCtrl.text.trim(),
        kode: _kodeCtrl.text.trim().toLowerCase(),
        deskripsi: _deskripsiCtrl.text.trim(),
        isAktif: _isAktif,
        gambar: _selectedImage,
      );
    } else {
      result = await MetodeTransaksiService.create(
        nama: _namaCtrl.text.trim(),
        kode: _kodeCtrl.text.trim().toLowerCase(),
        deskripsi: _deskripsiCtrl.text.trim(),
        isAktif: _isAktif,
        gambar: _selectedImage,
      );
    }

    setState(() => _isLoading = false);
    if (!mounted) return;

    final ok = result['success'] == true;
    if (ok) {
      Navigator.pop(context, true);
      return;
    }

    // Tampilkan error
    String msg = result['message'] ?? 'Gagal menyimpan';
    if (result['errors'] != null) {
      final errors = result['errors'] as Map<String, dynamic>;
      msg = errors.values
          .map((v) => v is List ? v.join(', ') : v.toString())
          .join('\n');
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('❌ $msg'),
      backgroundColor: AppColors.error,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Metode' : 'Tambah Metode',
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ── Upload Gambar QRIS ───────────────────────────
            Text('Gambar Barcode / QRIS',
                style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedImage != null
                        ? AppColors.primaryGold
                        : AppColors.surfaceBorder,
                    width: _selectedImage != null ? 2 : 1,
                  ),
                ),
                child: _buildImagePreview(),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tap untuk memilih gambar QR/barcode dari galeri',
              style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted),
            ),

            const SizedBox(height: 24),

            // ── Nama ─────────────────────────────────────────
            _label('Nama Metode'),
            TextFormField(
              controller: _namaCtrl,
              style: GoogleFonts.inter(color: AppColors.textPrimary),
              decoration: _inputDecoration('Contoh: QRIS BCA, Transfer BNI'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),

            // ── Kode ─────────────────────────────────────────
            _label('Kode (unik, huruf kecil)'),
            TextFormField(
              controller: _kodeCtrl,
              style: GoogleFonts.inter(color: AppColors.textPrimary),
              decoration: _inputDecoration('Contoh: qris, transfer, cash'),
              textCapitalization: TextCapitalization.none,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Kode wajib diisi';
                if (RegExp(r'\s').hasMatch(v)) return 'Kode tidak boleh ada spasi';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ── Deskripsi ────────────────────────────────────
            _label('Deskripsi (opsional)'),
            TextFormField(
              controller: _deskripsiCtrl,
              style: GoogleFonts.inter(color: AppColors.textPrimary),
              decoration: _inputDecoration('Contoh: Scan QR untuk pembayaran'),
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            // ── Toggle Aktif ─────────────────────────────────
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                const Icon(Icons.toggle_on_outlined, color: AppColors.primaryGold),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Status Aktif', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    Text('Metode ini tersedia saat checkout', style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted)),
                  ]),
                ),
                Switch(
                  value: _isAktif,
                  activeThumbColor: AppColors.primaryGold,
                  onChanged: (v) => setState(() => _isAktif = v),
                ),
              ]),
            ),

            const SizedBox(height: 32),

            // ── Tombol Simpan ────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      )
                    : Text(
                        _isEdit ? 'Simpan Perubahan' : 'Tambah Metode',
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
              ),
            ),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_selectedImage != null && _selectedImageBytes != null) {
      // Gambar baru dipilih — tampil via Image.memory (web-safe)
      return Stack(fit: StackFit.expand, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.memory(
            _selectedImageBytes!,
            fit: BoxFit.contain,
          ),
        ),
        Positioned(
          top: 8, right: 8,
          child: GestureDetector(
            onTap: () => setState(() {
              _selectedImage = null;
              _selectedImageBytes = null;
            }),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
              child: const Icon(Icons.close, color: Colors.white, size: 16),
            ),
          ),
        ),
        Positioned(
          bottom: 8, right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.primaryGold, borderRadius: BorderRadius.circular(6)),
            child: Text('Gambar Baru', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.black)),
          ),
        ),
      ]);
    }

    if (_existingImageUrl != null) {
      // Tampilkan gambar lama dari server
      return Stack(fit: StackFit.expand, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.file(
            File(_existingImageUrl!),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => _imageFallback(),
          ),
        ),
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(15)),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.camera_alt, color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Text('Tap untuk ganti gambar', style: GoogleFonts.inter(fontSize: 12, color: Colors.white)),
            ]),
          ),
        ),
      ]);
    }

    // Belum ada gambar
    return _imageFallback();
  }

  Widget _imageFallback() {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.qr_code_2_outlined, color: AppColors.primaryGold.withValues(alpha: 0.5), size: 56),
      const SizedBox(height: 12),
      Text('Tap untuk upload gambar', style: GoogleFonts.inter(fontSize: 13, color: AppColors.textMuted)),
      const SizedBox(height: 4),
      Text('JPG, PNG, WebP — maks 3 MB', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted)),
    ]);
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
    );
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(hintText: hint);
}
