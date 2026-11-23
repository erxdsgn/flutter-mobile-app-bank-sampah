import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../models/register_request.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import 'login_page.dart';
import 'register_success_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  final _namaController = TextEditingController();
  final _nikController = TextEditingController();
  final _noHpController = TextEditingController();
  final _anggotaController = TextEditingController();
  final _emailController = TextEditingController();
  final _alamatController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _isLoading = false;

  @override
  void dispose() {
    _namaController.dispose();
    _nikController.dispose();
    _noHpController.dispose();
    _anggotaController.dispose();
    _emailController.dispose();
    _alamatController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ==========================================
  // SUBMIT
  // ==========================================
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _isLoading = true);

    final request = RegisterRequest(
      nama: _namaController.text.trim(),
      nik: _nikController.text.trim(),
      noHp: _noHpController.text.trim(),
      jumlahAnggotaKeluarga:
          int.tryParse(_anggotaController.text.trim()) ?? 1,
      email: _emailController.text.trim().toLowerCase(),
      alamat: _alamatController.text.trim(),
      password: _passwordController.text,
    );

    final result = await _authService.register(request.toJson());

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      final user = result['user'];
      if (user is UserModel) {
        debugPrint('Register sukses: ${user.username}');
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const RegisterSuccessPage()),
        (route) => false,
      );
    } else {
      _showSnackBar(result['message'] ?? 'Registrasi gagal', isError: true);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.danger : AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ==========================================
  // UI
  // ==========================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidateMode,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tombol kembali
                IconButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  icon: const Icon(
                    Icons.arrow_back,
                    size: 26,
                    color: AppColors.text,
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),

                // Header
                Center(
                  child: Column(
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/images/register_avatar.png',
                          width: 88,
                          height: 88,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 88,
                            height: 88,
                            color: AppColors.surfaceTint,
                            child: const Icon(
                              Icons.person,
                              size: 44,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Buat Akun',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Gabung menjadi nasabah bank sampah sahabat ibu',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.subtitle,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 1. Nama Lengkap
                AppTextField(
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama anda...',
                  controller: _namaController,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  maxLength: 70,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                  ],
                  validator: (v) {
                    final nama = (v ?? '').trim();
                    if (nama.isEmpty) return 'Nama wajib diisi';
                    if (nama.length < 3) return 'Nama minimal 3 huruf';
                    if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(nama)) {
                      return 'Nama hanya boleh huruf';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // 2. NIK + WhatsApp Aktif
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'NIK',
                        hint: 'Nomor Induk Kependudukan...',
                        controller: _nikController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        maxLength: 16,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) {
                          final nik = (v ?? '').trim();
                          if (nik.isEmpty) return 'NIK wajib diisi';
                          if (nik.length != 16) return 'NIK harus 16 digit';
                          if (nik == '0000000000000000') {
                            return 'NIK tidak valid';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'WhatsApp Aktif',
                        hint: '0812345...',
                        controller: _noHpController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        maxLength: 14,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) {
                          final wa = (v ?? '').trim();
                          if (wa.isEmpty) return 'WhatsApp wajib diisi';
                          if (wa.length < 10) return 'Minimal 10 digit';
                          if (!wa.startsWith('08') && !wa.startsWith('62')) {
                            return 'Awali 08 atau 62';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 3. Email + Anggota Keluarga
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: AppTextField(
                        label: 'Email',
                        hint: 'contoh@gmail.com...',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        maxLength: 50,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        ],
                        validator: (v) {
                          final email = (v ?? '').trim().toLowerCase();
                          if (email.isEmpty) return 'Email wajib diisi';
                          if (!RegExp(r'^[a-z0-9._+-]+@gmail\.com$')
                              .hasMatch(email)) {
                            return 'Email harus @gmail.com';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: AppTextField(
                        label: 'Anggota Keluarga',
                        hint: '1 - 15',
                        controller: _anggotaController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        maxLength: 2,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) {
                          final raw = (v ?? '').trim();
                          if (raw.isEmpty) return 'Wajib diisi';
                          final n = int.tryParse(raw);
                          if (n == null || n < 1 || n > 15) {
                            return 'Isi 1 - 15';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 4. Alamat
                AppTextField(
                  label: 'Alamat',
                  hint: 'Jl. Letjen Suprapto...',
                  controller: _alamatController,
                  keyboardType: TextInputType.multiline,
                  maxLines: 3,
                  maxLength: 200,
                  validator: (v) {
                    final alamat = (v ?? '').trim();
                    if (alamat.isEmpty) return 'Alamat wajib diisi';
                    if (alamat.length < 10) {
                      return 'Alamat minimal 10 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // 5. Password + Konfirmasi Password
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Password',
                        hint: 'Minimal 8 karakter',
                        controller: _passwordController,
                        isPassword: true,
                        textInputAction: TextInputAction.next,
                        maxLength: 32,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        ],
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Password wajib diisi';
                          }
                          if (v.contains(' ')) {
                            return 'Tidak boleh pakai spasi';
                          }
                          if (v.length < 8) return 'Minimal 8 karakter';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'Konfirmasi Password',
                        hint: 'Ulangi password...',
                        controller: _confirmPasswordController,
                        isPassword: true,
                        maxLength: 32,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s')),
                        ],
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Konfirmasi wajib diisi';
                          }
                          if (v != _passwordController.text) {
                            return 'Password tidak sama';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Tombol Daftar
                PrimaryButton(
                  text: 'Daftar',
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _submit,
                ),
                const SizedBox(height: 14),

                // Link ke Login
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Sudah memiliki akun? ',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.subtitle,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                        ),
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}