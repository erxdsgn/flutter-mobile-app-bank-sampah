import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/primary_button.dart';
import '../auth/login_page.dart';
import '../auth/register_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final bool canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.0, -0.55),
            radius: 1.25,
            colors: [
              AppColors.primarySoft,
              AppColors.surfaceTint,
              AppColors.surfaceGrey,
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 12.0,
                    ),
                    child: Column(
                      children: [
                        // Header Tombol Kembali
                        SizedBox(
                          height: 42,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: canPop
                                ? InkWell(
                                    onTap: () => Navigator.pop(context),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.arrow_back_ios_new_rounded,
                                        size: 18,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Badge Aplikasi
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceTint,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.eco_rounded,
                                size: 15,
                                color: AppColors.primaryDark,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Bank Sampah Digital',
                                style: TextStyle(
                                  color: AppColors.primaryDark,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Judul Atas
                        const Text(
                          'Selamat Datang',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Login atau Daftar untuk menjadi nasabah',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.subtitle,
                            fontSize: 13.5,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Gambar Ilustrasi Tanpa Kotak Pembungkus
                        SizedBox(
                          height: (screenSize.height * 0.34).clamp(
                            210.0,
                            280.0,
                          ),
                          width: double.infinity,
                          child: Image.asset(
                            'assets/images/welcome.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.recycling_rounded,
                                  size: 88,
                                  color: AppColors.primary,
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Judul & Tagline Brand
                        const Text(
                          'Bank Sampah Sahabat Ibu',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Aplikasi Pengelolaan Sampah\nRumah Tangga dan Tabungan Cuan',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.subtitle,
                            fontSize: 13.5,
                            height: 1.5,
                          ),
                        ),

                        const Spacer(),
                        const SizedBox(height: 28),

                        // Tombol Utama (Menggunakan PrimaryButton)
                        PrimaryButton(
                          text: 'Buat Akun',
                          icon: Icons.person_add_alt_1_rounded,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const RegisterPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          text: 'Sudah Memiliki Akun',
                          isOutlined: true,
                          icon: Icons.login_rounded,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
