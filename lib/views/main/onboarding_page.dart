import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/primary_button.dart';
import 'welcome_page.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  void _goToWelcome(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const WelcomePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.85, -0.85),
            radius: 1.35,
            colors: [
              AppColors.primarySoft,
              AppColors.surfaceTint,
              AppColors.surfaceGrey,
            ],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- HEADER: TOMBOL KEMBALI (JIKA ADA HALAMAN SEBELUMNYA) ---
              if (Navigator.canPop(context))
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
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
                    ),
                  ),
                )
              else
                const SizedBox(height: 16),

              // --- KONTEN UTAMA ---
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),

                      // Badge Kategori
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

                      // Judul Utama
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'Pilah Sampah\n',
                              style: TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                                height: 1.18,
                                letterSpacing: -0.5,
                              ),
                            ),
                            TextSpan(
                              text: 'Jadi Lebih Untung!',
                              style: TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                                height: 1.18,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Deskripsi
                      const Text(
                        'Sampah tidak harus berakhir di tempat pembuangan. Kumpulkan, setor, dan ubah setiap kilogram sampahmu menjadi saldo digital yang bernilai!',
                        style: TextStyle(
                          color: AppColors.subtitle,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Ilustrasi Vektor
                      const Expanded(
                        child: Center(
                          child: _WasteToWalletIllustration(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- FOOTER: TOMBOL MULAI SEKARANG ---
              Container(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(
                    top: BorderSide(color: AppColors.neutralLight),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.text.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: PrimaryButton(
                  text: 'Mulai Sekarang',
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: () => _goToWelcome(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ILUSTRASI: PILAH SAMPAH -> SALDO TABUNGAN DIGITAL
// ============================================================================
class _WasteToWalletIllustration extends StatelessWidget {
  const _WasteToWalletIllustration();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double size = constraints.maxHeight.clamp(190.0, 275.0);
        return SizedBox(
          width: double.infinity,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Lingkaran Latar Soft Lime-Green
              Container(
                width: size * 0.86,
                height: size * 0.86,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primarySoft,
                      AppColors.surfaceTint,
                    ],
                  ),
                ),
              ),

              // Vektor Tempat Sampah Daur Ulang + Daun
              Positioned(
                bottom: size * 0.06,
                left: 24,
                child: CustomPaint(
                  size: Size(size * 0.52, size * 0.64),
                  painter: _RecyclingBinPainter(),
                ),
              ),

              // Kartu Saldo Tabungan Digital
              Positioned(
                top: size * 0.14,
                right: 12,
                child: Container(
                  width: 178,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primaryLight,
                        AppColors.primary,
                        AppColors.primaryDark,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryDark.withOpacity(0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Saldo Tabungan',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.92),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Rp 145.500',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.trending_up_rounded,
                              color: AppColors.accent,
                              size: 14,
                            ),
                            SizedBox(width: 4),
                            Text(
                              '+Rp 12.500 hari ini',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Badge Koin Rupiah Melayang
              Positioned(
                top: size * 0.06,
                left: 38,
                child: _buildCoinBadge('Rp'),
              ),

              // Badge Status Sampah Terpilah
              Positioned(
                bottom: size * 0.14,
                right: 26,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.text.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: AppColors.primaryDark,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        '3.2 kg Terpilah',
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCoinBadge(String label) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.accent, AppColors.primaryLight],
        ),
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.text,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ============================================================================
// CUSTOM PAINTER UNTUK VEKTOR TEMPAT SAMPAH DAUR ULANG
// ============================================================================
class _RecyclingBinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Daun Dekoratif di Belakang Tong
    final Paint leafPaint = Paint()..color = AppColors.accent;
    final Path leftLeaf = Path()
      ..moveTo(w * 0.22, h * 0.85)
      ..quadraticBezierTo(0, h * 0.55, w * 0.14, h * 0.35)
      ..quadraticBezierTo(w * 0.32, h * 0.52, w * 0.25, h * 0.85)
      ..close();
    canvas.drawPath(leftLeaf, leafPaint);

    // Botol & Kardus di dalam Tong
    final Paint bottlePaint = Paint()..color = const Color(0xFF38BDF8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.16, w * 0.16, h * 0.26),
        const Radius.circular(6),
      ),
      bottlePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.32, h * 0.10, w * 0.08, h * 0.07),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF0284C7),
    );

    final Paint cardboardPaint = Paint()..color = const Color(0xFFFBBF24);
    canvas.save();
    canvas.translate(w * 0.56, h * 0.24);
    canvas.rotate(0.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w * 0.22, height: h * 0.24),
        const Radius.circular(4),
      ),
      cardboardPaint,
    );
    canvas.restore();

    // Badan Tempat Sampah
    final Paint binBodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.primaryLight, AppColors.primary],
      ).createShader(Rect.fromLTWH(0, h * 0.32, w, h * 0.65));

    final Path binPath = Path()
      ..moveTo(w * 0.18, h * 0.36)
      ..lineTo(w * 0.82, h * 0.36)
      ..lineTo(w * 0.74, h * 0.94)
      ..quadraticBezierTo(w * 0.73, h * 0.98, w * 0.68, h * 0.98)
      ..lineTo(w * 0.32, h * 0.98)
      ..quadraticBezierTo(w * 0.27, h * 0.98, w * 0.26, h * 0.94)
      ..close();
    canvas.drawPath(binPath, binBodyPaint);

    // Tutup Tong
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.31, w * 0.72, h * 0.07),
        const Radius.circular(6),
      ),
      Paint()..color = AppColors.primaryDark,
    );

    // Lingkaran Putih & Ikon Daur Ulang di Tengah Tong
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.66),
      w * 0.16,
      Paint()..color = Colors.white.withOpacity(0.22),
    );
    final Paint ringPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.5, h * 0.66), radius: w * 0.09),
      0.2,
      4.8,
      false,
      ringPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}