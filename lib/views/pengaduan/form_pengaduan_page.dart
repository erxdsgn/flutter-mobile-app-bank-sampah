import 'dart:io';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/app_colors.dart';
import '../../services/pengaduan_service.dart';
import '../../widgets/app_dropdown_field.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/skeleton_box.dart';

class FormPengaduanPage extends StatefulWidget {
  final PengaduanService service;

  const FormPengaduanPage({super.key, required this.service});

  @override
  State<FormPengaduanPage> createState() => _FormPengaduanPageState();
}

class _FormPengaduanPageState extends State<FormPengaduanPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _picker = ImagePicker();

  static const List<String> _kategoriKeys = [
    'layanan_petugas',
    'jadwal_lokasi',
    'jenis_harga',
    'kendala_aplikasi',
    'saran_masukan',
    'lainnya',
  ];

  static const Map<String, String> _kategoriLabels = {
    'layanan_petugas': 'Layanan Petugas',
    'jadwal_lokasi': 'Jadwal & Lokasi',
    'jenis_harga': 'Jenis & Harga Sampah',
    'kendala_aplikasi': 'Kendala Aplikasi',
    'saran_masukan': 'Saran & Masukan',
    'lainnya': 'Lainnya',
  };

  String _kategori = _kategoriKeys.first;
  File? _fotoFile;
  bool _submitting = false;

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  Future<void> _pilihFoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _fotoFile = File(picked.path));
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      await widget.service.kirimPengaduan(
        kategori: _kategori,
        judul: _judulCtrl.text,
        deskripsi: _deskripsiCtrl.text,
        fotoBukti: _fotoFile,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaduan berhasil dikirim.'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$e'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildSubmittingSkeleton() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 140, height: 14, borderRadius: 6),
          SizedBox(height: 10),
          SkeletonBox(width: double.infinity, height: 14, borderRadius: 6),
          SizedBox(height: 8),
          SkeletonBox(width: 220, height: 14, borderRadius: 6),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(title: 'Kirim Pengaduan'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppDropdownField<String>(
              label: 'Kategori',
              hint: 'Pilih kategori pengaduan',
              value: _kategori,
              items: _kategoriKeys,
              itemLabel: (key) => _kategoriLabels[key] ?? key,
              onChanged: (val) {
                if (val != null) setState(() => _kategori = val);
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Judul Pengaduan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _judulCtrl,
              decoration: InputDecoration(
                hintText: 'Contoh: Jadwal jemput belum masuk',
                hintStyle: const TextStyle(color: AppColors.hint),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: _inputBorder(AppColors.border),
                focusedBorder: _inputBorder(AppColors.primary, width: 1.5),
                errorBorder: _inputBorder(AppColors.danger),
                focusedErrorBorder: _inputBorder(AppColors.danger, width: 1.5),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul wajib diisi.' : null,
            ),
            const SizedBox(height: 16),
            const Text(
              'Deskripsi Laporan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: _deskripsiCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Jelaskan kendala atau masukan secara singkat...',
                hintStyle: const TextStyle(color: AppColors.hint),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: _inputBorder(AppColors.border),
                focusedBorder: _inputBorder(AppColors.primary, width: 1.5),
                errorBorder: _inputBorder(AppColors.danger),
                focusedErrorBorder: _inputBorder(AppColors.danger, width: 1.5),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Deskripsi wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              text: _fotoFile == null
                  ? 'Pilih Foto Bukti (Opsional)'
                  : 'Ganti Foto Bukti',
              onPressed: _pilihFoto,
              isOutlined: true,
              icon: FluentIcons.image_24_regular,
            ),
            if (_fotoFile != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _fotoFile!,
                  height: 165,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            if (_submitting) ...[
              const SizedBox(height: 16),
              _buildSubmittingSkeleton(),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              text: 'Kirim Pengaduan',
              isLoading: _submitting,
              onPressed: _simpan,
            ),
          ],
        ),
      ),
    );
  }
}