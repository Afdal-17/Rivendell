import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../models/pemasok.dart';
import '../../../services/transaksi_service.dart';
import '../../../widgets/custom_text_field.dart';

class PemasokFormScreen extends StatefulWidget {
  final Pemasok? pemasok;
  const PemasokFormScreen({super.key, this.pemasok});

  @override
  State<PemasokFormScreen> createState() => _PemasokFormScreenState();
}

class _PemasokFormScreenState extends State<PemasokFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.pemasok != null) {
      _namaController.text = widget.pemasok!.nama;
      _teleponController.text = widget.pemasok!.telepon;
      _alamatController.text = widget.pemasok!.alamat;
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final body = {
        'nama': _namaController.text,
        'telepon': _teleponController.text,
        'alamat': _alamatController.text,
      };

      Map<String, dynamic> res;
      if (widget.pemasok == null) {
        res = await TransaksiService.createPemasok(body);
      } else {
        res = await TransaksiService.updatePemasok(widget.pemasok!.id, body);
      }

      if (res['success'] == true && mounted) {
        Navigator.pop(context, true);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Terjadi kesalahan')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.pemasok != null;
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Pemasok' : 'Tambah Pemasok', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CustomTextField(
              label: 'Nama Pemasok',
              hint: 'Masukkan nama pemasok',
              controller: _namaController,
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Telepon',
              hint: 'Masukkan nomor telepon',
              controller: _teleponController,
              keyboardType: TextInputType.phone,
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Alamat',
              hint: 'Masukkan alamat pemasok',
              controller: _alamatController,
              maxLines: 3,
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGold,
                  foregroundColor: AppColors.primaryBlack,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: AppColors.primaryBlack)
                    : Text('SIMPAN', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
