import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../main/main_navigation.dart';
import 'check_email_page.dart';
import 'forgot_password_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool('remember_me') ?? false;
    final savedEmail = prefs.getString('saved_email') ?? '';
    if (!mounted) return;
    if (remember && savedEmail.isNotEmpty) {
      setState(() {
        _rememberMe = true;
        _identifierController.text = savedEmail;
      });
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ==========================================
  // AMBIL FCM TOKEN & KIRIM KE LARAVEL
  // ==========================================
  Future<void> _updateFcmToken() async {
    try {
      NotificationSettings settings = await FirebaseMessaging.instance
          .requestPermission(alert: true, badge: true, sound: true);

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        String? token = await FirebaseMessaging.instance.getToken();

        if (token != null) {
          debugPrint('=== FCM TOKEN BERHASIL DIDAPAT ===');
          debugPrint(token);

          final response = await ApiService.post(
            'update-fcm-token',
            body: jsonEncode({'fcm_token': token}),
          );

          if (response.statusCode == 200) {
            debugPrint('FCM Token berhasil dikirim ke Laravel');
          } else {
            debugPrint('Gagal mengirim token ke Laravel: ${response.body}');
          }
        }
      } else {
        debugPrint('Izin notifikasi ditolak pengguna');
      }
    } catch (e) {
      debugPrint('Gagal mendapatkan FCM Token: $e');
    }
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

    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;
    final result = await _authService.login(identifier, password);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      final String token = result['token'];
      final UserModel user = result['user'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString(
        'nama_warga',
        (user.profil?.nama ?? user.username).toUpperCase(),
      );

      // Simpan preferensi "Ingat saya"
      await prefs.setBool('remember_me', _rememberMe);
      if (_rememberMe) {
        await prefs.setString('saved_email', identifier);
      } else {
        await prefs.remove('saved_email');
      }

      // Simpan data rekening dan saldo dari profil API
      final profil = user.profil;
      await prefs.setDouble('saldo_warga', profil?.saldo ?? 0.0);
      await prefs.setString('nama_bank_ewallet', profil?.namaBankEwallet ?? '');
      await prefs.setString('nomor_rekening', profil?.nomorRekening ?? '');
      await prefs.setString(
        'nama_pemilik_rekening',
        profil?.namaPemilikRekening ?? '',
      );
      await prefs.setString(
        'status_rekening',
        profil?.statusRekening ?? 'unverified',
      );

      await _updateFcmToken();

      if (!mounted) return;
      _showSnackBar('Login berhasil', isError: false);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => MainNavigation(
            userName: (user.profil?.nama ?? user.username).toUpperCase(),
            tokenWarga: token,
          ),
        ),
        (route) => false,
      );
    } else if (result['requiresVerification'] == true) {
      final targetEmail =
          (result['email'] != null && result['email'].toString().isNotEmpty)
          ? result['email'].toString()
          : identifier;

      _showSnackBar(
        result['message'] ??
            'Email belum dikonfirmasi. Silakan cek email Anda.',
        isError: true,
      );

      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CheckEmailPage(email: targetEmail)),
      );
    } else {
      _showSnackBar(result['message'] ?? 'Login gagal', isError: true);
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
  Widget _buildCheckbox() {
    return GestureDetector(
      onTap: () => setState(() => _rememberMe = !_rememberMe),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: _rememberMe ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: _rememberMe ? AppColors.primary : AppColors.border,
                width: 1.5,
              ),
            ),
            child: _rememberMe
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 10),
          const Text(
            'Ingat saya',
            style: TextStyle(fontSize: 14, color: AppColors.text),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            const vPadding = 12.0 + 24.0;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - vPadding,
                ),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _autovalidateMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (Navigator.of(context).canPop())
                          IconButton(
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                            icon: const Icon(
                              Icons.arrow_back,
                              size: 26,
                              color: AppColors.text,
                            ),
                            onPressed: () => Navigator.of(context).maybePop(),
                          )
                        else
                          const SizedBox(height: 48),
                        const Spacer(flex: 2),

                        Center(
                          child: Column(
                            children: [
                              ClipOval(
                                child: Image.asset(
                                  'assets/images/login_avatar.png',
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
                              const SizedBox(height: 14),
                              const Text(
                                'Login Akun',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Mulai Ubah Sampah Jadi Rupiah',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.subtitle,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        AppTextField(
                          label: 'Email',
                          hint: 'contoh@gmail.com...',
                          controller: _identifierController,
                          keyboardType: TextInputType.emailAddress,
                          maxLength: 50,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Email wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        AppTextField(
                          label: 'Password',
                          hint: 'Password minimal 8...',
                          controller: _passwordController,
                          isPassword: true,
                          maxLength: 32,
                          textInputAction: TextInputAction.done,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Password wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            _buildCheckbox(),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ForgotPasswordPage(),
                                ),
                              ),
                              child: const Text(
                                'Lupa Password?',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),

                        PrimaryButton(
                          text: 'Login',
                          isLoading: _isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 14),

                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Belum memiliki akun? ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.subtitle,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const RegisterPage(),
                                  ),
                                ),
                                child: const Text(
                                  'Daftar',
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
                        const Spacer(flex: 3),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
