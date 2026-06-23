import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/pemasok.dart';
import '../../models/produk.dart';
import '../../models/ukuran_produk.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/produk_provider.dart';
import '../../services/transaksi_service.dart';
import '../../widgets/custom_text_field.dart';

class PembelianFormScreen extends StatefulWidget {
  const PembelianFormScreen({Key? key}) : super(key: key);

  @override
  State<PembelianFormScreen> createState() => _PembelianFormScreenState();
}

class _PembelianFormScreenState extends State<PembelianFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _catatanController = TextEditingController();
  final _diskonController = TextEditingController(text: '0');
  
  Pemasok? _selectedPemasok;
  DateTime _tanggal = DateTime.now();
  String _status = 'selesai';
  bool _isLoading = false;

  List<Pemasok> _pemasokList = [];
  final List<Map<String, dynamic>> _items = [];

  final _fmt = NumberFormat.currency(locale: 'id', symbol: 'Rp', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _loadPemasok();
    Future.microtask(() {
      if (mounted) context.read<ProdukProvider>().loadProduk();
    });
  }

  Future<void> _loadPemasok() async {
    final data = await TransaksiService.getPemasokList();
    if (mounted) setState(() => _pemasokList = data);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _tanggal = picked);
  }

  void _showAddItemDialog() {
    Produk? selectedProduk;
    UkuranProduk? selectedUkuran;
    final qtyController = TextEditingController(text: '1');
    final hargaController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final produkList = context.read<ProdukProvider>().produkList;
            
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                left: 20, right: 20, top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tambah Barang', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 20),
                  
                  // Pilih Produk
                  Text('Pilih Produk', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Produk>(
                    value: selectedProduk,
                    dropdownColor: AppColors.surface,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.primaryBlack,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                    items: produkList.map((e) => DropdownMenuItem(value: e, child: Text('${e.kode} - ${e.nama}', style: GoogleFonts.inter(color: AppColors.textPrimary)))).toList(),
                    onChanged: (v) {
                      setModalState(() {
                        selectedProduk = v;
                        selectedUkuran = null;
                        hargaController.text = '';
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Pilih Ukuran
                  if (selectedProduk != null && selectedProduk!.ukuranProduk != null && selectedProduk!.ukuranProduk!.isNotEmpty) ...[
                    Text('Ukuran / Varian', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<UkuranProduk>(
                      value: selectedUkuran,
                      dropdownColor: AppColors.surface,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.primaryBlack,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                      items: selectedProduk!.ukuranProduk!.map((e) => DropdownMenuItem(value: e, child: Text('${e.ukuran} - ${e.warna} (Stok: ${e.stok})', style: GoogleFonts.inter(color: AppColors.textPrimary)))).toList(),
                      onChanged: (v) {
                        setModalState(() {
                          selectedUkuran = v;
                          hargaController.text = v!.hargaPembelian.toString();
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Qty & Harga
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: CustomTextField(
                          label: 'Qty',
                          controller: qtyController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: CustomTextField(
                          label: 'Harga Beli Satuan',
                          controller: hargaController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        if (selectedUkuran == null) return;
                        final qty = int.tryParse(qtyController.text) ?? 1;
                        final harga = double.tryParse(hargaController.text) ?? 0;
                        setState(() {
                          _items.add({
                            'produk': selectedProduk,
                            'ukuran': selectedUkuran,
                            'ukuran_produk_id': selectedUkuran!.id,
                            'qty': qty,
                            'harga': harga,
                            'subtotal': qty * harga,
                          });
                        });
                        Navigator.pop(ctx);
                      },
                      child: Text('Simpan Item', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.surface)),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submit() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tambahkan minimal 1 barang!'), backgroundColor: AppColors.error));
      return;
    }
    if (_selectedPemasok == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih pemasok terlebih dahulu!'), backgroundColor: AppColors.error));
      return;
    }

    setState(() => _isLoading = true);

    double totalHarga = _items.fold(0, (sum, item) => sum + item['subtotal']);
    double diskon = double.tryParse(_diskonController.text) ?? 0;
    double totalBayar = totalHarga - diskon;

    final userId = context.read<AuthProvider>().user?.id ?? 0;
    final noPembelian = 'PB-${DateTime.now().millisecondsSinceEpoch}';

    final data = {
      'no_pembelian': noPembelian,
      'pemasok_id': _selectedPemasok!.id,
      'user_id': userId,
      'total_harga': totalHarga,
      'diskon': diskon,
      'total_bayar': totalBayar,
      'status': _status,
      'catatan': _catatanController.text.trim(),
      'tanggal_pembelian': DateFormat('yyyy-MM-dd').format(_tanggal),
      'barang': _items.map((e) => {
        'ukuran_produk_id': e['ukuran_produk_id'],
        'qty': e['qty'],
        'harga_beli': e['harga'],
        'subtotal': e['subtotal'],
      }).toList(),
    };

    final res = await TransaksiService.createPembelian(data);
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
    double totalHarga = _items.fold(0, (sum, item) => sum + item['subtotal']);
    double diskon = double.tryParse(_diskonController.text) ?? 0;
    double totalBayar = totalHarga - diskon;

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('Buat Pembelian', style: GoogleFonts.outfit(color: AppColors.textPrimary)),
        iconTheme: const IconThemeData(color: AppColors.primaryGold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Form
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Informasi Pembelian', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  const SizedBox(height: 16),
                  
                  Text('Pemasok (Supplier)', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Pemasok>(
                    value: _selectedPemasok,
                    dropdownColor: AppColors.surface,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.primaryBlack,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                    items: _pemasokList.map((e) => DropdownMenuItem(value: e, child: Text(e.nama, style: GoogleFonts.inter(color: AppColors.textPrimary)))).toList(),
                    onChanged: (v) => setState(() => _selectedPemasok = v),
                    hint: Text('Pilih Pemasok', style: GoogleFonts.inter(color: AppColors.textMuted)),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tanggal', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: _pickDate,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                                decoration: BoxDecoration(color: AppColors.primaryBlack, borderRadius: BorderRadius.circular(10)),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(DateFormat('dd/MM/yy').format(_tanggal), style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 13), overflow: TextOverflow.ellipsis),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.calendar_today, color: AppColors.textMuted, size: 14),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Status', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _status,
                              isExpanded: true,
                              dropdownColor: AppColors.surface,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.primaryBlack,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'pending', child: Text('Pending', style: TextStyle(color: AppColors.textPrimary, fontSize: 13), overflow: TextOverflow.ellipsis)),
                                DropdownMenuItem(value: 'selesai', child: Text('Selesai (Masuk Stok)', style: TextStyle(color: AppColors.textPrimary, fontSize: 13), overflow: TextOverflow.ellipsis)),
                              ],
                              onChanged: (v) => setState(() => _status = v!),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Item List
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Daftar Barang', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      TextButton.icon(
                        onPressed: _showAddItemDialog,
                        icon: const Icon(Icons.add, color: AppColors.primaryGold, size: 18),
                        label: Text('Tambah', style: GoogleFonts.inter(color: AppColors.primaryGold, fontWeight: FontWeight.w600)),
                      )
                    ],
                  ),
                  if (_items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: Text('Belum ada barang ditambahkan', style: GoogleFonts.inter(color: AppColors.textMuted))),
                    ),
                  ..._items.asMap().entries.map((e) {
                    final i = e.key;
                    final item = e.value;
                    return Container(
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.primaryBlack, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${item['produk'].nama} - ${item['ukuran'].ukuran}', style: GoogleFonts.inter(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text('${item['qty']} x ${_fmt.format(item['harga'])}', style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 12)),
                              ],
                            ),
                          ),
                          Text(_fmt.format(item['subtotal']), style: GoogleFonts.outfit(color: AppColors.primaryGold, fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.error),
                            onPressed: () => setState(() => _items.removeAt(i)),
                          )
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    label: 'Diskon Keseluruhan (Rp)',
                    controller: _diskonController,
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Subtotal', style: GoogleFonts.inter(color: AppColors.textSecondary)),
                      Text(_fmt.format(totalHarga), style: GoogleFonts.inter(color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Diskon', style: GoogleFonts.inter(color: AppColors.textSecondary)),
                      Text('- ${_fmt.format(diskon)}', style: GoogleFonts.inter(color: AppColors.error)),
                    ],
                  ),
                  const Divider(color: AppColors.surfaceBorder, height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Bayar', style: GoogleFonts.outfit(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(_fmt.format(totalBayar), style: GoogleFonts.outfit(color: AppColors.primaryGold, fontWeight: FontWeight.bold, fontSize: 20)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Catatan',
                    controller: _catatanController,
                    maxLines: 2,
                  ),
                ],
              ),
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
                    : Text('Simpan Pembelian', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.surface)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
