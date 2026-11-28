import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../widgets/app_dropdown_field.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/skeleton_box.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  bool _isEditMode = false;
  bool _isLoading = true;
  bool _isSaving = false;

  // Controller untuk Mode Edit
  final _namaController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _waController = TextEditingController();
  final _alamatController = TextEditingController();
  final _anggotaController = TextEditingController();

  String? _selectedKelompok;
  final List<String> _kelompokList = ["A (Perumahan)", "B (Luar Perumahan)"];

  // Variabel untuk menyimpan data saat Mode Lihat (Read-Only)
  String _viewNama = '-';
  String _viewUsername = '-';
  String _viewEmail = '-';
  String _viewWa = '-';
  String _viewAlamat = '-';
  String _viewKelompok = '-';
  String _viewAnggota = '-';

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _waController.dispose();
    _alamatController.dispose();
    _anggotaController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserData({bool showLoading = false}) async {
    if (showLoading && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final response = await ApiService.get('me');
      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final user = data['data'] ?? {};
        final profil = user['profil'] ?? {};

        final prefs = await SharedPreferences.getInstance();

        final namaApi = (profil['nama'] ?? '').toString();
        final usernameApi = (user['username'] ?? '').toString();
        final emailApi = (user['email'] ?? '').toString();
        final waApi = (profil['no_hp'] ?? '').toString();
        final alamatApi = (profil['alamat'] ?? '').toString();

        // Fallback ke SharedPreferences jika API mengembalikan kosong/null
        final namaFinal =
            namaApi.isNotEmpty ? namaApi : (prefs.getString('nama_warga') ?? '');
        final usernameFinal = usernameApi.isNotEmpty
            ? usernameApi
            : (prefs.getString('username') ?? '');
        final emailFinal =
            emailApi.isNotEmpty ? emailApi : (prefs.getString('email') ?? '');
        final waFinal =
            waApi.isNotEmpty ? waApi : (prefs.getString('no_hp') ?? '');
        final alamatFinal =
            alamatApi.isNotEmpty ? alamatApi : (prefs.getString('alamat') ?? '');

        // Simpan ke prefs agar konsisten di halaman lain
        if (usernameFinal.isNotEmpty) {
          await prefs.setString('username', usernameFinal);
        }
        if (emailFinal.isNotEmpty) {
          await prefs.setString('email', emailFinal);
        }
        if (waFinal.isNotEmpty) {
          await prefs.setString('no_hp', waFinal);
        }
        if (alamatFinal.isNotEmpty) {
          await prefs.setString('alamat', alamatFinal);
        }

        setState(() {
          // Isi Controller untuk Form
          _namaController.text = namaFinal;
          _usernameController.text = usernameFinal;
          _emailController.text = emailFinal;
          _waController.text = waFinal;
          _alamatController.text = alamatFinal;
          _anggotaController.text =
              profil['jumlah_anggota_keluarga']?.toString() ?? '1';

          final kelompokApi = profil['kelompok'] ?? prefs.getString('kelompok');
          if (kelompokApi != null && _kelompokList.contains(kelompokApi)) {
            _selectedKelompok = kelompokApi;
          } else {
            _selectedKelompok = null;
          }

          // Isi Variabel untuk Tampilan Read-Only
          _viewNama = namaFinal.isNotEmpty ? namaFinal : '-';
          _viewUsername = usernameFinal.isNotEmpty ? usernameFinal : '-';
          _viewEmail = emailFinal.isNotEmpty ? emailFinal : '-';
          _viewWa = waFinal.isNotEmpty ? waFinal : '-';
          _viewAlamat = alamatFinal.isNotEmpty ? alamatFinal : '-';
          _viewKelompok = _selectedKelompok ?? 'Belum dipilih';
          _viewAnggota = "${profil['jumlah_anggota_keluarga'] ?? 1} Orang";

          _isLoading = false;
        });
      } else {
        await _fallbackToPrefs();
      }
    } catch (e) {
      await _fallbackToPrefs();
    }
  }

  Future<void> _fallbackToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      final nama = prefs.getString('nama_warga') ?? '';
      final username = prefs.getString('username') ?? '';
      final email = prefs.getString('email') ?? '';
      final wa = prefs.getString('no_hp') ?? '';
      final alamat = prefs.getString('alamat') ?? '';
      final kelompok = prefs.getString('kelompok');

      _namaController.text = nama;
      _usernameController.text = username;
      _emailController.text = email;
      _waController.text = wa;
      _alamatController.text = alamat;

      if (kelompok != null && _kelompokList.contains(kelompok)) {
        _selectedKelompok = kelompok;
      }

      _viewNama = nama.isNotEmpty ? nama : '-';
      _viewUsername = username.isNotEmpty ? username : '-';
      _viewEmail = email.isNotEmpty ? email : '-';
      _viewWa = wa.isNotEmpty ? wa : '-';
      _viewAlamat = alamat.isNotEmpty ? alamat : '-';
      _viewKelompok = _selectedKelompok ?? 'Belum dipilih';

      _isLoading = false;
    });
  }

  void _toggleEdit() {
    setState(() {
      _isEditMode = !_isEditMode;
      _autovalidateMode = AutovalidateMode.disabled;

      // Jika batal edit, kembalikan controller & dropdown ke data asli dari _view*
      if (!_isEditMode) {
        _namaController.text = _viewNama == '-' ? '' : _viewNama;
        _usernameController.text = _viewUsername == '-' ? '' : _viewUsername;
        _emailController.text = _viewEmail == '-' ? '' : _viewEmail;
        _waController.text = _viewWa == '-' ? '' : _viewWa;
        _alamatController.text = _viewAlamat == '-' ? '' : _viewAlamat;
        _anggotaController.text = _viewAnggota.replaceAll(' Orang', '').trim();

        _selectedKelompok =
            _viewKelompok == 'Belum dipilih' ? null : _viewKelompok;
      }
    });
  }

  Future<void> _saveChanges() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _isSaving = true);

    try {
      final waTrimmed = _waController.text.trim();
      final alamatTrimmed = _alamatController.text.trim();
      final namaTrimmed = _namaController.text.trim();
      final usernameTrimmed = _usernameController.text.trim();
      final emailTrimmed = _emailController.text.trim().toLowerCase();

      final bodyData = <String, dynamic>{
        'username': usernameTrimmed,
        'email': emailTrimmed,
        'nama': namaTrimmed,
        if (_selectedKelompok != null) 'kelompok': _selectedKelompok,
        if (waTrimmed.isNotEmpty) 'no_hp': waTrimmed,
        'jumlah_anggota_keluarga':
            int.tryParse(_anggotaController.text.trim()) ?? 1,
        if (alamatTrimmed.isNotEmpty) 'alamat': alamatTrimmed,
      };

      final response = await ApiService.put(
        'update-profile',
        body: jsonEncode(bodyData),
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);
      setState(() => _isSaving = false);

      if (response.statusCode == 200 && data['status'] == 'success') {
        final profilServer = data['data']?['profil'] ?? {};
        final waServer = (profilServer['no_hp'] ?? waTrimmed).toString();
        final alamatServer = (profilServer['alamat'] ?? alamatTrimmed).toString();
        final kelompokServer =
            profilServer['kelompok']?.toString() ?? _selectedKelompok;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('nama_warga', namaTrimmed.toUpperCase());
        await prefs.setString('username', usernameTrimmed);
        await prefs.setString('email', emailTrimmed);
        await prefs.setString('no_hp', waServer);
        await prefs.setString('alamat', alamatServer);
        if (kelompokServer != null) {
          await prefs.setString('kelompok', kelompokServer);
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? "Profil berhasil diperbarui!"),
            backgroundColor: AppColors.primary,
          ),
        );

        setState(() {
          _isEditMode = false;
          _autovalidateMode = AutovalidateMode.disabled;
          _viewNama = namaTrimmed;
          _viewUsername = usernameTrimmed;
          _viewEmail = emailTrimmed;
          _viewWa = waServer.isNotEmpty ? waServer : '-';
          _viewAlamat = alamatServer.isNotEmpty ? alamatServer : '-';
          _viewKelompok = kelompokServer ?? 'Belum dipilih';
          _viewAnggota =
              "${int.tryParse(_anggotaController.text.trim()) ?? 1} Orang";
        });
        await _fetchUserData(showLoading: true);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Gagal memperbarui profil'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Koneksi error: $e"),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Widget _buildKelompokField() {
    return AppDropdownField<String>(
      label: "Kelompok",
      hint: "Pilih",
      value: _selectedKelompok,
      items: _kelompokList,
      onChanged: (val) {
        setState(() => _selectedKelompok = val);
      },
      validator: (val) {
        if (val == null || val.trim().isEmpty) {
          return "Kelompok wajib dipilih";
        }
        return null;
      },
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool isLast = false,
    bool isBadge = false,
    bool copyable = false,
  }) {
    final isUnset = value == 'Belum dipilih' || value == '-';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.45),
                  width: 1,
                ),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                if (isBadge)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isUnset
                          ? const Color(0xFFFEF3C7)
                          : AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isUnset
                            ? const Color(0xFFB45309)
                            : AppColors.primary,
                      ),
                    ),
                  )
                else
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
              ],
            ),
          ),
          if (copyable && value != '-' && value.isNotEmpty)
            IconButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("$label berhasil disalin"),
                    duration: const Duration(seconds: 1),
                    backgroundColor: AppColors.textDark,
                  ),
                );
              },
              icon: const Icon(
                Icons.copy_rounded,
                size: 18,
                color: AppColors.muted,
              ),
              tooltip: "Salin $label",
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyView() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow("Nama Lengkap", _viewNama),
          _buildInfoRow("Nama Pengguna (Username)", _viewUsername),
          _buildInfoRow("Email", _viewEmail, copyable: true),
          _buildInfoRow("Nomor WhatsApp", _viewWa, copyable: true),
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.45),
                  width: 1,
                ),
              ),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildInfoRow(
                      "Kelompok",
                      _viewKelompok,
                      isLast: true,
                      isBadge: true,
                    ),
                  ),
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: AppColors.border.withValues(alpha: 0.45),
                  ),
                  Expanded(
                    child: _buildInfoRow(
                      "Anggota Keluarga",
                      _viewAnggota,
                      isLast: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildInfoRow("Alamat Lengkap", _viewAlamat, isLast: true),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(6, (index) {
            final isLast = index == 5;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom: BorderSide(
                          color: AppColors.border.withValues(alpha: 0.45),
                        ),
                      ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(width: 90, height: 11),
                  const SizedBox(height: 8),
                  SkeletonBox(
                    width: index == 5 ? double.infinity : 180,
                    height: index == 5 ? 32 : 16,
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: PrimaryAppBar(
        title: "Informasi Pribadi",
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _toggleEdit,
              child: Text(
                _isEditMode ? "Batal" : "Edit",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? _buildSkeleton()
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _isEditMode
                    ? Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.border.withValues(alpha: 0.55),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: _autovalidateMode,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppTextField(
                                label: "Nama Lengkap",
                                hint: "Masukkan nama lengkap...",
                                controller: _namaController,
                                keyboardType: TextInputType.name,
                                maxLength: 70,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[a-zA-Z ]'),
                                  ),
                                ],
                                validator: (v) {
                                  final nama = (v ?? '').trim();
                                  if (nama.isEmpty) return "Nama wajib diisi";
                                  if (nama.length < 3) {
                                    return "Nama minimal 3 huruf";
                                  }
                                  if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(nama)) {
                                    return "Nama hanya boleh huruf";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: "Nama Pengguna (Username)",
                                hint: "Masukkan username...",
                                controller: _usernameController,
                                maxLength: 30,
                                inputFormatters: [
                                  FilteringTextInputFormatter.deny(
                                    RegExp(r'\s'),
                                  ),
                                ],
                                validator: (v) {
                                  final username = (v ?? '').trim();
                                  if (username.isEmpty) {
                                    return "Username wajib diisi";
                                  }
                                  if (username.length < 3) {
                                    return "Username minimal 3 karakter";
                                  }
                                  if (username.contains(' ')) {
                                    return "Username tidak boleh pakai spasi";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: "Email",
                                hint: "Email aktif...",
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                maxLength: 50,
                                inputFormatters: [
                                  FilteringTextInputFormatter.deny(
                                    RegExp(r'\s'),
                                  ),
                                ],
                                validator: (v) {
                                  final email = (v ?? '').trim().toLowerCase();
                                  if (email.isEmpty) {
                                    return "Email wajib diisi";
                                  }
                                  final emailRegex = RegExp(
                                    r'^[\w\-\.+]+@([\w\-]+\.)+[\w\-]{2,}$',
                                  );
                                  if (!emailRegex.hasMatch(email)) {
                                    return "Format email tidak valid";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: "Nomor WhatsApp",
                                hint: "0812345...",
                                controller: _waController,
                                keyboardType: TextInputType.phone,
                                maxLength: 14,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                validator: (v) {
                                  final wa = (v ?? '').trim();
                                  if (wa.isEmpty) {
                                    return "WhatsApp wajib diisi";
                                  }
                                  if (wa.length < 10) {
                                    return "Minimal 10 digit";
                                  }
                                  if (!wa.startsWith('08') &&
                                      !wa.startsWith('62')) {
                                    return "Awali 08 atau 62";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _buildKelompokField(),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: AppTextField(
                                      label: "Anggota Keluarga",
                                      hint: "Cth: 4",
                                      controller: _anggotaController,
                                      keyboardType: TextInputType.number,
                                      maxLength: 2,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      validator: (v) {
                                        final raw = (v ?? '').trim();
                                        if (raw.isEmpty) return "Wajib diisi";
                                        final n = int.tryParse(raw);
                                        if (n == null || n < 1 || n > 15) {
                                          return "Isi angka 1 - 15";
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              AppTextField(
                                label: "Alamat Lengkap",
                                hint: "Jalan, Perumahan, RT/RW...",
                                controller: _alamatController,
                                maxLines: 2,
                                maxLength: 200,
                                keyboardType: TextInputType.multiline,
                                validator: (v) {
                                  final alamat = (v ?? '').trim();
                                  if (alamat.isEmpty) {
                                    return "Alamat wajib diisi";
                                  }
                                  if (alamat.length < 10) {
                                    return "Alamat minimal 10 karakter";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 24),
                              PrimaryButton(
                                text: "Simpan Perubahan",
                                isLoading: _isSaving,
                                onPressed: _saveChanges,
                              ),
                            ],
                          ),
                        ),
                      )
                    : _buildReadOnlyView(),
              ),
            ),
    );
  }
}