import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../models/item_setoran_model.dart';
import '../../models/kategori_sampah_model.dart';
import '../../widgets/app_dropdown_field.dart';

class TambahSampahPage extends StatefulWidget {
  final List<KategoriSampahModel> daftarKategori;
  final String namaWarga;
  final List<ItemSetoranModel> itemYangSudahAda;
  final ScrollController? scrollController;

  /// Map total per satuan yang sudah ada di keranjang (misal: {'kg': 80, 'pcs': 10})
  final Map<String, double> totalPerSatuanSaatIni;

  const TambahSampahPage({
    super.key,
    required this.daftarKategori,
    required this.namaWarga,
    required this.itemYangSudahAda,
    this.scrollController,
    this.totalPerSatuanSaatIni = const {},
  });

  @override
  State<TambahSampahPage> createState() => _TambahSampahPageState();
}

class _TambahSampahPageState extends State<TambahSampahPage> {
  KategoriSampahModel? _kategori;
  final _jumlahController = TextEditingController();
  String? _inputError;

  @override
  void dispose() {
    _jumlahController.dispose();
    super.dispose();
  }

  String get _satuanAktif => _kategori?.satuan ?? 'kg';

  double get _jumlah =>
      double.tryParse(_jumlahController.text.replaceAll(',', '.')) ?? 0;

  double get _subtotal => (_kategori?.hargaSatuan ?? 0) * _jumlah;

  /// Batas maksimal global khusus untuk satuan yang sedang dipilih
  double get _batasTotalSatuanIni =>
      Formatters.maxTotalSetoran(_satuanAktif);

  /// Batas maksimal per jenis khusus untuk satuan yang sedang dipilih
  double get _batasPerJenisSatuanIni =>
      Formatters.maxPerJenis(_satuanAktif);

  /// Total yang sudah masuk keranjang khusus untuk satuan yang sedang dipilih
  double get _totalSatuanIniSaatIni =>
      widget.totalPerSatuanSaatIni[_satuanAktif.toLowerCase().trim()] ?? 0.0;

  /// Sisa kuota global khusus untuk satuan yang sedang dipilih
  double get _sisaKuotaSatuanIni =>
      (_batasTotalSatuanIni - _totalSatuanIniSaatIni).clamp(0, double.infinity);

  /// Batas efektif = nilai terkecil antara batas per jenis dan sisa kuota satuan tersebut
  double get _batasEfektif => _batasPerJenisSatuanIni < _sisaKuotaSatuanIni
      ? _batasPerJenisSatuanIni
      : _sisaKuotaSatuanIni;

  bool get _isMelebihiBatas => _jumlah > _batasEfektif;

  void _validateInput(String raw) {
    final normalized = raw.replaceAll(',', '.');
    final separatorCount = '.'.allMatches(normalized).length;

    setState(() {
      if (raw.isEmpty) {
        _inputError = null;
      } else if (separatorCount > 1) {
        _inputError = 'Format angka tidak valid';
      } else if (_kategori != null &&
          !Formatters.bolehDesimal(_satuanAktif) &&
          separatorCount > 0) {
        _inputError = 'Satuan $_satuanAktif tidak boleh desimal';
      } else if (_kategori != null && _sisaKuotaSatuanIni <= 0) {
        _inputError =
            'Kuota total untuk satuan $_satuanAktif sudah penuh (${Formatters.jumlah(_batasTotalSatuanIni, _satuanAktif)})';
      } else if (_jumlah > _batasEfektif) {
        _inputError =
            'Melebihi batas maksimal ${Formatters.jumlah(_batasEfektif, _satuanAktif)}';
      } else {
        _inputError = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final kategoriTersedia = widget.daftarKategori.where((k) {
      return !widget.itemYangSudahAda
          .any((item) => item.kategori.idKategori == k.idKategori);
    }).toList();

    final satuan = _satuanAktif;
    final canSave = _kategori != null &&
        _jumlah > 0 &&
        !_isMelebihiBatas &&
        _inputError == null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          controller: widget.scrollController,
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 14),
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

              // Info sisa kuota satuan aktif (jika sudah mendekati batas total satuan tersebut)
              if (_kategori != null &&
                  _sisaKuotaSatuanIni < _batasPerJenisSatuanIni) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.warningBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          size: 16, color: AppColors.warningText),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Sisa kuota $satuan: ${Formatters.jumlah(_sisaKuotaSatuanIni, satuan)} dari ${Formatters.jumlah(_batasTotalSatuanIni, satuan)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.warningText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Dropdown Kategori
              AppDropdownField<KategoriSampahModel>(
                label: 'Kategori Sampah',
                hint: 'Pilih kategori',
                value: _kategori,
                items: kategoriTersedia,
                itemLabel: (k) =>
                    '${k.namaKategori} — ${Formatters.rupiah(k.hargaSatuan)}/${k.satuan}',
                onChanged: (v) {
                  setState(() {
                    _kategori = v;
                    // Jika kategori baru tidak boleh desimal, bersihkan tanda koma/titik yang terlanjur diketik
                    if (v != null &&
                        !Formatters.bolehDesimal(v.satuan) &&
                        _jumlahController.text.contains(RegExp(r'[.,]'))) {
                      final bulat = _jumlah.floor();
                      _jumlahController.text =
                          bulat > 0 ? bulat.toString() : '';
                    }
                    _validateInput(_jumlahController.text);
                  });
                },
              ),
              const SizedBox(height: 18),

              // Input Jumlah
              TextField(
                key: ValueKey('input_jumlah_$satuan'),
                controller: _jumlahController,
                keyboardType: Formatters.keyboardTypeSatuan(satuan),
                inputFormatters: Formatters.inputFormattersSatuan(satuan),
                decoration: InputDecoration(
                  labelText: 'Jumlah ($satuan)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixText: satuan,
                  helperText:
                      'Maks. ${Formatters.jumlah(_batasEfektif, satuan)} per jenis',
                  errorText: _inputError,
                ),
                onChanged: _validateInput,
              ),
              const SizedBox(height: 20),

              // Preview Subtotal
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceGrey,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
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
              ),
              const SizedBox(height: 22),

              // Tombol Simpan
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      canSave ? AppColors.primary : AppColors.neutralLight,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: canSave
                    ? () {
                        final nilaiSimpan = Formatters.bolehDesimal(satuan)
                            ? _jumlah
                            : _jumlah.roundToDouble();
                        Navigator.pop(
                          context,
                          ItemSetoranModel(
                            kategori: _kategori!,
                            jumlah: nilaiSimpan,
                          ),
                        );
                      }
                    : null,
                child: Text(
                  'Simpan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: canSave ? Colors.white : AppColors.hint,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}