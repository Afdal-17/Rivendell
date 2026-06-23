import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/transaksi_service.dart';
import '../../widgets/custom_text_field.dart';

class PengeluaranFormScreen extends StatefulWidget {
  const PengeluaranFormScreen({Key? key}) : super(key: key);

  @override
  State<PengeluaranFormScreen> createState() => _PengeluaranFormScreenState();
}

class _PengeluaranFormScreenState extends State<PengeluaranFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _jumlahController = TextEditingController();
  final _deskripsiController = TextEditingController();
  String _kategori = 'Operasional';
  DateTime _tanggal = DateTime.now();
  bool _isLoading = false;

  final List<String> _kategoriList = ['Operasional', 'Gaji', 'Listrik & Air', 'Lainnya'];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _tanggal = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final data = {
      'user_id': context.read<AuthProvider>().user?.id ?? 0,
      'judul': _judulController.text.trim(),
      'kategori_pengeluaran': _kategori,
      'jumlah': double.tryParse(_jumlahController.text.trim()) ?? 0,
      'deskripsi': _deskripsiController.text.trim(),
      'tanggal_pengeluaran': DateFormat('yyyy-MM-dd').format(_tanggal),
    };

    final res = await TransaksiService.createPengeluaran(data);
    setState(() => _isLoading = false);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res['message']),
        backgroundColor: res['success'] == true ? AppColors.success : AppColors.error,
      ));
      if (res['success'] == true) Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Catat Pengeluaran', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.primaryGold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: 'Judul Pengeluaran',
                controller: _judulController,
                validator: (v) => v!.isEmpty ? 'Judul tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              Text('Kategori Pengeluaran', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _kategori,
                dropdownColor: AppColors.surface,
                style: GoogleFonts.inter(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
                items: _kategoriList.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _kategori = v!),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Jumlah (Rp)',
                controller: _jumlahController,
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Jumlah tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              Text('Tanggal', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat('dd MMM yyyy').format(_tanggal), style: GoogleFonts.inter(color: AppColors.textPrimary)),
                      const Icon(Icons.calendar_today, color: AppColors.textMuted, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Deskripsi / Catatan (Opsional)',
                controller: _deskripsiController,
                maxLines: 3,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGold,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: AppColors.surface)
                      : Text('Simpan Pengeluaran', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.surface)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
