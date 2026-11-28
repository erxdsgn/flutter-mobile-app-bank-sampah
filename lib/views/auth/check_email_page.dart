import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../widgets/primary_button.dart';
import '../main/main_navigation.dart';
import 'login_page.dart';

class CheckEmailPage extends StatefulWidget {
  final String email;

  const CheckEmailPage({
    super.key,
    required this.email,
  });

  @override
  State<CheckEmailPage> createState() => _CheckEmailPageState();
}

class _CheckEmailPageState extends State<CheckEmailPage> {
  final _authService = AuthService();

  bool _isChecking = false;
  bool _isResending = false;
  int _resendSeconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _resendSeconds = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds > 0) {
        setState(() => _resendSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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

  Future<void> _checkConfirmed() async {
    setState(() => _isChecking = true);

    final result = await _authService.checkEmailVerificationStatus(
      email: widget.email,
    );

    if (!mounted) return;
    setState(() => _isChecking = false);

    if (result['success'] == true && result['verified'] == true) {
      final String token = result['token'] as String;
      final UserModel user = result['user'] as UserModel;

      _showSnackBar('Email berhasil dikonfirmasi', isError: false);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => MainNavigation(
            userName: (user.profil?.nama ?? user.username).toUpperCase(),
            tokenWarga: token,
          ),
        ),
        (route) => false,
      );
    } else {
      _showSnackBar(
        result['message'] ??
            'Email belum dikonfirmasi. Silakan klik link di email Anda.',
        isError: true,
      );
    }
  }

  Future<void> _resendLink() async {
    if (_resendSeconds > 0 || _isResending) return;

    setState(() => _isResending = true);
    final result = await _authService.resendVerificationLink(widget.email);

    if (!mounted) return;
    setState(() => _isResending = false);

    if (result['success'] == true) {
      _startResendTimer();
      _showSnackBar(
        result['message'] ?? 'Link konfirmasi baru telah dikirim ke email Anda.',
        isError: false,
      );
    } else {
      _showSnackBar(
        result['message'] ?? 'Gagal mengirim ulang link konfirmasi.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceGrey,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.text),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.mark_email_unread_outlined,
                size: 88,
                color: AppColors.primary,
              ),
              const SizedBox(height: 20),
              const Text(
                'Konfirmasi Email Anda',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Kami telah mengirim link konfirmasi ke:\n${widget.email}\n\nBuka kotak masuk (atau folder spam) dan klik tombol konfirmasi sebelum masuk ke aplikasi.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                text: 'Saya Sudah Konfirmasi',
                isLoading: _isChecking,
                onPressed: _checkConfirmed,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Belum menerima email? ',
                    style: TextStyle(fontSize: 12, color: AppColors.subtitle),
                  ),
                  if (_isResending)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  else if (_resendSeconds > 0)
                    Text(
                      'Kirim ulang (${_resendSeconds}d)',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.subtitle,
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: _resendLink,
                      child: const Text(
                        'Kirim ulang link',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                },
                child: const Text(
                  'Kembali ke halaman Login',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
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