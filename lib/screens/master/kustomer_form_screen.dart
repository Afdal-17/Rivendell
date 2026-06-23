import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../models/kustomer.dart';
import '../../../services/transaksi_service.dart';
import '../../../widgets/custom_text_field.dart';

class KustomerFormScreen extends StatefulWidget {
  final Kustomer? kustomer;
  const KustomerFormScreen({super.key, this.kustomer});

  @override
  State<KustomerFormScreen> createState() => _KustomerFormScreenState();
}

class _KustomerFormScreenState extends State<KustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.kustomer != null) {
      _namaController.text = widget.kustomer!.nama;
      _teleponController.text = widget.kustomer!.telepon ?? '';
      _alamatController.text = widget.kustomer!.alamat ?? '';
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
      if (widget.kustomer == null) {
        res = await TransaksiService.createKustomer(body);
      } else {
        res = await TransaksiService.updateKustomer(widget.kustomer!.id, body);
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
    final isEdit = widget.kustomer != null;
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Kustomer' : 'Tambah Kustomer', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CustomTextField(
              label: 'Nama Kustomer',
              hint: 'Masukkan nama kustomer',
              controller: _namaController,
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Telepon',
              hint: 'Masukkan telepon (opsional)',
              controller: _teleponController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            CustomTextField(
              label: 'Alamat',
              hint: 'Masukkan alamat (opsional)',
              controller: _alamatController,
              maxLines: 3,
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
