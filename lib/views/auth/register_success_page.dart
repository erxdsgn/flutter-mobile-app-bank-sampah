import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/primary_button.dart';
import 'login_page.dart';

class RegisterSuccessPage extends StatelessWidget {
  const RegisterSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 24),

              // Judul
              const Text(
                "Akun Berhasil Dibuat!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),

              // Sub-judul
              const Text(
                "Selamat! Akun Anda sudah aktif dan siap\ndigunakan.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.subtitle,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const Spacer(),

              // Gambar Ilustrasi
              Image.asset(
                'assets/images/RegisterSuccess.png',
                height: (screenHeight * 0.38).clamp(250.0, 320.0),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.check_circle_outline,
                    size: 200,
                    color: AppColors.primary,
                  );
                },
              ),

              const Spacer(),

              // Teks Bawah
              const Text(
                "Pendaftaran berhasil. Silakan masuk untuk mulai\nmenggunakan aplikasi.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.subtitle,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),

              // Teks "Sukses!" Tebal
              const Text(
                "Sukses!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 32),

              // Tombol Konfirmasi
              PrimaryButton(
                text: 'Konfirmasi',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}