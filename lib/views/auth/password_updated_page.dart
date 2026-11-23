import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/primary_button.dart';
import 'login_page.dart';

class PasswordUpdatedPage extends StatelessWidget {
  const PasswordUpdatedPage({super.key});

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
              const Text(
                "Password Diperbarui!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Berhasil! Kata sandi baru Anda telah aktif.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.subtitle, fontSize: 12),
              ),
              const Spacer(),
              Image.asset(
                'assets/images/PasswordUpdated.png',
                height: (screenHeight * 0.36).clamp(235.0, 290.0),
                fit: BoxFit.contain,
              ),
              const Spacer(),
              const Text(
                "Kata sandi berhasil diubah. Silakan masuk kembali.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.subtitle, fontSize: 12),
              ),
              const SizedBox(height: 6),
              const Text(
                "Sukses!",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 24),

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
            ],
          ),
        ),
      ),
    );
  }
}