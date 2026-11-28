import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../models/item_setoran_model.dart';
import '../../models/kategori_sampah_model.dart';
import '../../services/setoran_service.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/skeleton_box.dart';
import '../../widgets/waste_item_tile.dart';
import 'tambah_sampah_page.dart';

class SetorSampahPage extends StatefulWidget {
  final String? token;
  final String? namaWarga;

  const SetorSampahPage({
    super.key,
    this.token,
    this.namaWarga,
  });

  @override
  State<SetorSampahPage> createState() => _SetorSampahPageState();
}

class _SetorSampahPageState extends State<SetorSampahPage> {
  final _service = SetoranService();
  final _picker = ImagePicker();

  List<KategoriSampahModel> _categories = [];
  final List<ItemSetoranModel> _items = [];
  File? _fotoSetoran;
  int? _fotoSizeBytes;

  bool _isLoadingCategories = true;
  String? _categoryError;
  bool _isSubmitting = false;

  String? _resolvedToken;
  String _resolvedNamaWarga = 'WARGA';

  static const int _maxFotoBytes = 2 * 1024 * 1024;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    final prefs = await SharedPreferences.getInstance();

    _resolvedToken = (widget.token != null && widget.token!.isNotEmpty)
        ? widget.token
        : prefs.getString('auth_token');

    _resolvedNamaWarga =
        (widget.namaWarga != null && widget.namaWarga!.isNotEmpty)
            ? widget.namaWarga!
            : (prefs.getString('nama_warga') ?? 'WARGA');

    if (mounted) setState(() {});
    _loadKategori();
  }

  Future<void> _loadKategori() async {
    setState(() {
      _isLoadingCategories = true;
      _categoryError = null;
    });

    try {
      if (_resolvedToken == null || _resolvedToken!.isEmpty) {
        throw Exception('Sesi berakhir, silakan login ulang.');
      }

      final res = await _service.getKategori(_resolvedToken!);
      if (!mounted) return;
      setState(() {
        _categories = res;
        _isLoadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
        _categoryError = _errorMessage(e);
      });
    }
  }

  String _errorMessage(Object e) {
    if (e is SocketException) {
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }
    if (e is TimeoutException) return 'Koneksi terlalu lambat, coba lagi.';
    return e.toString().replaceFirst('Exception: ', '');
  }

  String _formatUkuranFile(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  double get _totalPendapatan =>
      _items.fold<double>(0, (sum, i) => sum + i.subtotal);

  /// Menghitung total jumlah yang dikelompokkan berdasarkan masing-masing satuannya
  Map<String, double> get _totalPerSatuan {
    final totals = <String, double>{};
    for (final item in _items) {
      final unit = item.kategori.satuan.toLowerCase().trim();
      totals[unit] = (totals[unit] ?? 0) + item.jumlah;
    }
    return totals;
  }

  /// Mengecek satuan mana saja yang melebihi batas maksimalnya
  List<String> get _daftarPesanMelebihiBatas {
    final errors = <String>[];
    _totalPerSatuan.forEach((satuan, total) {
      final batas = Formatters.maxTotalSetoran(satuan);
      if (total > batas) {
        errors.add(
          'Total $satuan (${Formatters.jumlah(total, satuan)}) melebihi batas maks. ${Formatters.jumlah(batas, satuan)}',
        );
      }
    });
    return errors;
  }

  bool get _isMelebihiBatas => _daftarPesanMelebihiBatas.isNotEmpty;

  String get _summaryTotalSampah {
    if (_items.isEmpty) return '0 kg';
    final totals = <String, double>{};
    for (final item in _items) {
      final unit = item.kategori.satuan;
      totals[unit] = (totals[unit] ?? 0) + item.jumlah;
    }
    return totals.entries
        .map((e) => Formatters.jumlah(e.value, e.key))
        .join(' | ');
  }

  Future<void> _tambahSampah() async {
    if (_categories.isEmpty) {
      _showSnackBar('Kategori sampah belum tersedia', isError: true);
      return;
    }

    final res = await showModalBottomSheet<ItemSetoranModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.48,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollController) {
            return TambahSampahPage(
              daftarKategori: _categories,
              namaWarga: _resolvedNamaWarga,
              itemYangSudahAda: _items,
              scrollController: scrollController,
              totalPerSatuanSaatIni: _totalPerSatuan,
            );
          },
        );
      },
    );

    if (res == null || !mounted) return;

    setState(() {
      final index = _items.indexWhere(
        (i) => i.kategori.idKategori == res.kategori.idKategori,
      );
      if (index >= 0) {
        final total = _items[index].jumlah + res.jumlah;
        final satuan = _items[index].kategori.satuan;
        final jumlahAkhir = Formatters.bolehDesimal(satuan)
            ? double.parse(total.toStringAsFixed(2))
            : total.roundToDouble();

        _items[index] = ItemSetoranModel(
          kategori: _items[index].kategori,
          jumlah: jumlahAkhir,
        );
      } else {
        _items.add(res);
      }
    });

    if (_isMelebihiBatas && mounted) {
      _showSnackBar(
        '${_daftarPesanMelebihiBatas.first}. Silakan kurangi.',
        isError: true,
      );
    }
  }

  Future<void> _pilihFoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1280,
      );
      if (picked == null) return;

      final file = File(picked.path);
      final bytes = await file.length();

      if (bytes > _maxFotoBytes) {
        if (mounted) {
          _showSnackBar(
            'Ukuran foto (${_formatUkuranFile(bytes)}) melebihi batas maksimal 2 MB. '
            'Coba kompres atau pilih foto lain.',
            isError: true,
          );
        }
        return;
      }

      if (mounted) {
        setState(() {
          _fotoSetoran = file;
          _fotoSizeBytes = bytes;
        });
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar(
          'Gagal mengambil foto, periksa izin kamera/galeri aplikasi',
          isError: true,
        );
      }
    }
  }

  void _showSumberFotoSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pilih Sumber Foto',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Cukup 1 foto untuk seluruh setoran (Maks. 2 MB)',
                style: TextStyle(fontSize: 12, color: AppColors.subtitle),
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.border),
                ),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.primary,
                  ),
                ),
                title: const Text(
                  'Ambil dari Kamera',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                subtitle: const Text(
                  'Foto langsung tumpukan sampah Anda',
                  style: TextStyle(fontSize: 12, color: AppColors.subtitle),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pilihFoto(ImageSource.camera);
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.border),
                ),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primary,
                  ),
                ),
                title: const Text(
                  'Pilih dari Galeri',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                subtitle: const Text(
                  'Gunakan foto yang sudah tersimpan (Maks. 2 MB)',
                  style: TextStyle(fontSize: 12, color: AppColors.subtitle),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pilihFoto(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _previewFotoFull() {
    if (_fotoSetoran == null) return;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.overlayDark,
        insetPadding: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                child: Image.file(_fotoSetoran!, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: CircleAvatar(
                backgroundColor: AppColors.overlayScrim,
                child: IconButton(
                  icon: const Icon(Icons.close, color: AppColors.surfaceWhite),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_items.isEmpty) {
      _showSnackBar('Tambahkan minimal 1 jenis sampah', isError: true);
      return;
    }

    if (_isMelebihiBatas) {
      _showSnackBar(_daftarPesanMelebihiBatas.first, isError: true);
      return;
    }

    if (_resolvedToken == null || _resolvedToken!.isEmpty) {
      _showSnackBar('Sesi berakhir, silakan login ulang', isError: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Kirim Setoran?',
          style: TextStyle(color: AppColors.text),
        ),
        content: Text(
          'Anda akan mengirim ${_items.length} jenis sampah '
          'dengan estimasi pendapatan ${Formatters.rupiah(_totalPendapatan)}.\n\n'
          'Pastikan data sudah benar. Setoran tidak dapat dibatalkan setelah dikirim.',
          style: const TextStyle(
            fontSize: 13,
            height: 1.45,
            color: AppColors.subtitle,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.subtitle),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.surfaceWhite,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Kirim'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSubmitting = true);
    try {
      final responseData = await _service.submitSetoran(
        token: _resolvedToken!,
        items: _items,
        foto: _fotoSetoran,
      );
      if (!mounted) return;

      await _persistSaldoFromResponse(responseData);

      _showSnackBar('Setoran sampah berhasil dikirim', isError: false);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_errorMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _persistSaldoFromResponse(Map<String, dynamic>? response) async {
    if (response == null) return;
    try {
      final saldo = _extractSaldoFromResponse(response);
      if (saldo == null) return;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('saldo', saldo);
      debugPrint('💾 Saldo terbaru disimpan ke prefs: $saldo');
    } catch (_) {}
  }

  double? _extractSaldoFromResponse(Map<String, dynamic> response) {
    final candidates = <dynamic>[
      response['saldo'],
      response['balance'],
      response['wallet_saldo'],
    ];
    final data = response['data'];
    if (data is Map) {
      candidates.addAll([
        data['saldo'],
        data['balance'],
        data['wallet_saldo'],
      ]);
      final user = data['user'];
      if (user is Map) {
        final profil = user['profil'];
        if (profil is Map) candidates.add(profil['saldo']);
        candidates.add(user['saldo']);
      }
      final warga = data['warga'];
      if (warga is Map) candidates.add(warga['saldo']);
    }

    for (final raw in candidates) {
      if (raw == null) continue;
      if (raw is num) return raw.toDouble();
      if (raw is String) {
        final parsed = _parseSaldoString(raw);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  double? _parseSaldoString(String raw) {
    String s = raw.trim().replaceAll('Rp', '').replaceAll(' ', '');
    if (s.isEmpty) return null;

    final hasDot = s.contains('.');
    final hasComma = s.contains(',');

    if (hasDot && hasComma) {
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else if (hasDot) {
      final parts = s.split('.');
      if (parts.length > 2 ||
          (parts.length == 2 &&
              parts.last.length == 3 &&
              parts.first.length <= 3)) {
        s = s.replaceAll('.', '');
      }
    } else if (hasComma) {
      s = s.replaceAll(',', '.');
    }

    return double.tryParse(s);
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: AppColors.surfaceWhite),
          ),
          backgroundColor: isError ? AppColors.danger : AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(title: 'Setor Sampah'),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _isLoadingCategories
                    ? const _SetorSampahSkeleton()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Daftar Sampah Disetor',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.text,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Tambahkan satu atau beberapa jenis sampah',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.subtitle,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_items.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoft,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${_items.length} Jenis',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          if (_items.isEmpty)
                            _EmptyItems(onTambah: _tambahSampah)
                          else ...[
                            for (final item in _items)
                              WasteItemTile(
                                key: ValueKey(item.kategori.idKategori),
                                item: item,
                                onDelete: () =>
                                    setState(() => _items.remove(item)),
                              ),
                            const SizedBox(height: 4),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.surfaceWhite,
                                foregroundColor: AppColors.primary,
                                minimumSize: const Size.fromHeight(48),
                                side: BorderSide(
                                  color: (_isLoadingCategories ||
                                          _categoryError != null)
                                      ? AppColors.border
                                      : AppColors.primary,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.add_circle_outline,
                                  size: 20),
                              label: const Text(
                                'Tambah Jenis Sampah Lain',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: (_isLoadingCategories ||
                                      _categoryError != null)
                                  ? null
                                  : _tambahSampah,
                            ),
                          ],
                          if (_categoryError != null) ...[
                            const SizedBox(height: 12),
                            _CategoryError(
                              message: _categoryError!,
                              onRetry: _loadKategori,
                            ),
                          ],
                          const SizedBox(height: 22),
                          _FotoSetoranCard(
                            foto: _fotoSetoran,
                            ukuranLabel: _fotoSizeBytes != null
                                ? _formatUkuranFile(_fotoSizeBytes!)
                                : null,
                            onPilihFoto: _showSumberFotoSheet,
                            onHapusFoto: () => setState(() {
                              _fotoSetoran = null;
                              _fotoSizeBytes = null;
                            }),
                            onPreviewFoto: _previewFotoFull,
                          ),
                          const SizedBox(height: 22),
                          _RingkasanSetoranCard(
                            totalSampah: _summaryTotalSampah,
                            totalPendapatan:
                                Formatters.rupiah(_totalPendapatan),
                          ),
                        ],
                      ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.surfaceWhite,
                border: Border(
                  top: BorderSide(color: AppColors.border),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isMelebihiBatas)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${_daftarPesanMelebihiBatas.join('\n')}. Silakan kurangi.',
                        style: const TextStyle(
                          color: AppColors.danger,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (_items.isEmpty || _isMelebihiBatas)
                          ? AppColors.neutralLight
                          : AppColors.primary,
                      foregroundColor: (_items.isEmpty || _isMelebihiBatas)
                          ? AppColors.hint
                          : AppColors.surfaceWhite,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: (_isLoadingCategories ||
                            _isSubmitting ||
                            _items.isEmpty ||
                            _isMelebihiBatas)
                        ? null
                        : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: AppColors.surfaceWhite,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Kirim Setoran',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: (_items.isEmpty || _isMelebihiBatas)
                                      ? AppColors.hint
                                      : AppColors.surfaceWhite,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 20,
                                color: (_items.isEmpty || _isMelebihiBatas)
                                    ? AppColors.hint
                                    : AppColors.surfaceWhite,
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FotoSetoranCard extends StatelessWidget {
  final File? foto;
  final String? ukuranLabel;
  final VoidCallback onPilihFoto;
  final VoidCallback onHapusFoto;
  final VoidCallback onPreviewFoto;

  const _FotoSetoranCard({
    required this.foto,
    required this.ukuranLabel,
    required this.onPilihFoto,
    required this.onHapusFoto,
    required this.onPreviewFoto,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Foto Bukti Sampah',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.neutralLight,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text(
                'Opsional',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.subtitle,
                ),
              ),
            ),
            const Spacer(),
            const Text(
              'Maks. 2 MB',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: AppColors.subtitle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Cukup 1 foto untuk seluruh jenis sampah dalam setoran ini',
          style: TextStyle(fontSize: 12, color: AppColors.subtitle),
        ),
        const SizedBox(height: 12),
        if (foto == null)
          InkWell(
            onTap: onPilihFoto,
            borderRadius: BorderRadius.circular(16),
            child: CustomPaint(
              painter: _DashedRectPainter(
                color: AppColors.primary.withOpacity(0.5),
                strokeWidth: 1.5,
                radius: 16,
              ),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceTint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add_a_photo_outlined,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tambah Foto Setoran',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Kamera atau galeri (JPG/PNG, maks. 2 MB)',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.subtitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.subtitle,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Stack(
                  children: [
                    GestureDetector(
                      onTap: onPreviewFoto,
                      child: Image.file(
                        foto!,
                        height: 190,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Row(
                        children: [
                          _PhotoOverlayButton(
                            icon: Icons.refresh_rounded,
                            label: 'Ganti',
                            onTap: onPilihFoto,
                          ),
                          const SizedBox(width: 8),
                          _PhotoOverlayButton(
                            icon: Icons.delete_outline_rounded,
                            label: 'Hapus',
                            isDanger: true,
                            onTap: onHapusFoto,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      left: 10,
                      child: GestureDetector(
                        onTap: onPreviewFoto,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.overlayScrimSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.zoom_in_rounded,
                                  size: 14, color: AppColors.surfaceWhite),
                              SizedBox(width: 4),
                              Text(
                                'Perbesar',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.surfaceWhite,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          ukuranLabel != null
                              ? '1 foto terlampir ($ukuranLabel)'
                              : '1 foto terlampir',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      const Text(
                        'Maks. 2 MB',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.subtitle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PhotoOverlayButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDanger;

  const _PhotoOverlayButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDanger
          ? AppColors.danger.withOpacity(0.92)
          : AppColors.overlayScrim,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppColors.surfaceWhite),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.surfaceWhite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingkasanSetoranCard extends StatelessWidget {
  final String totalSampah;
  final String totalPendapatan;

  const _RingkasanSetoranCard({
    required this.totalSampah,
    required this.totalPendapatan,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Perkiraan Berat',
                style: TextStyle(fontSize: 13, color: AppColors.subtitle),
              ),
              Text(
                totalSampah,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.divider),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Estimasi Pendapatan',
                style: TextStyle(fontSize: 13, color: AppColors.subtitle),
              ),
              Text(
                totalPendapatan,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Estimasi awal. Berat & nilai final disesuaikan saat penimbangan petugas.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.primaryDark,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyItems extends StatelessWidget {
  final VoidCallback onTambah;
  const _EmptyItems({required this.onTambah});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceTint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.delete_outline,
              size: 30,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada sampah ditambahkan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pilih kategori sampah dan masukkan perkiraan berat untuk mulai menyetor.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.subtitle,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size.fromHeight(46),
              side: const BorderSide(color: AppColors.primary, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add, size: 20),
            label: const Text(
              'Tambah Sampah',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            onPressed: onTambah,
          ),
        ],
      ),
    );
  }
}

class _SetorSampahSkeleton extends StatelessWidget {
  const _SetorSampahSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      children: const [
        SkeletonBox(width: 200, height: 20),
        SizedBox(height: 8),
        SkeletonBox(width: 250, height: 14),
        SizedBox(height: 20),
        SkeletonBox(width: double.infinity, height: 190, borderRadius: 16),
        SizedBox(height: 20),
        SkeletonBox(width: double.infinity, height: 84, borderRadius: 16),
        SizedBox(height: 20),
        SkeletonBox(width: double.infinity, height: 130, borderRadius: 16),
      ],
    );
  }
}

class _CategoryError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _CategoryError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: AppColors.danger.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 20, color: AppColors.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: AppColors.danger),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'Coba lagi',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;

  _DashedRectPainter({
    required this.color,
    this.strokeWidth = 1.5,
    this.radius = 16,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(radius),
        ),
      );

    const dashWidth = 6.0;
    const dashSpace = 4.0;

    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0.0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.radius != radius;
}