// lib/views/setoran/tambah_sampah_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../models/item_setoran_model.dart';
import '../../models/kategori_sampah_model.dart';
import '../../widgets/app_dropdown_field.dart';

class TambahSampahPage extends StatefulWidget {
  final List<KategoriSampahModel> daftarKategori;
  final String namaWarga;
  final List<ItemSetoranModel> itemYangSudahAda;

  const TambahSampahPage({
    super.key,
    required this.daftarKategori,
    required this.namaWarga,
    required this.itemYangSudahAda,
  });

  @override
  State<TambahSampahPage> createState() => _TambahSampahPageState();
}

class _TambahSampahPageState extends State<TambahSampahPage> {
  KategoriSampahModel? _kategori;
  final _jumlahController = TextEditingController();

  // Batas Maksimal Per Kategori
  static const double _batasMaksimal = 50.0;

  @override
  void dispose() {
    _jumlahController.dispose();
    super.dispose();
  }

  double get _jumlah =>
      double.tryParse(_jumlahController.text.replaceAll(',', '.')) ?? 0;
  double get _subtotal => (_kategori?.hargaSatuan ?? 0) * _jumlah;

  @override
  Widget build(BuildContext context) {
    final kategoriTersedia = widget.daftarKategori.where((k) {
      return !widget.itemYangSudahAda
          .any((item) => item.kategori.idKategori == k.idKategori);
    }).toList();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // Header
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tambah Sampah',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Dropdown Kategori Modern
            AppDropdownField<KategoriSampahModel>(
              label: 'Kategori Sampah',
              hint: 'Pilih kategori',
              value: _kategori,
              items: kategoriTersedia,
              itemLabel: (k) =>
                  '${k.namaKategori} — ${Formatters.rupiah(k.hargaSatuan)}/${k.satuan}',
              onChanged: (v) => setState(() => _kategori = v),
            ),
            const SizedBox(height: 16),

            // Input Jumlah
            TextField(
              controller: _jumlahController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: InputDecoration(
                labelText: 'Jumlah (${_kategori?.satuan ?? 'kg'})',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: _kategori?.satuan ?? 'kg',
                helperText: 'Maks. $_batasMaksimal ${_kategori?.satuan ?? 'kg'}',
                errorText: _jumlah > _batasMaksimal
                    ? 'Melebihi batas maksimal $_batasMaksimal'
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // Preview Subtotal
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtotal',
                  style: TextStyle(fontSize: 14, color: AppColors.subtitle),
                ),
                Text(
                  Formatters.rupiah(_subtotal),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tombol Simpan
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: (_kategori == null ||
                      _jumlah <= 0 ||
                      _jumlah > _batasMaksimal)
                  ? null
                  : () {
                      Navigator.pop(
                        context,
                        ItemSetoranModel(
                          kategori: _kategori!,
                          jumlah: _jumlah,
                        ),
                      );
                    },
              child: const Text(
                'Simpan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}