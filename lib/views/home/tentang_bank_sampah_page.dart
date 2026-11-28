import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/app_colors.dart';
import '../../../../widgets/primary_app_bar.dart';

class TentangBankSampahPage extends StatelessWidget {
  const TentangBankSampahPage({super.key});

  Future<void> _launchWhatsApp(BuildContext context) async {
    final Uri uri = Uri.parse("https://wa.me/6282141055878");
    try {
      final bool launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak bisa membuka WhatsApp'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak bisa membuka WhatsApp'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(title: "Bank Sampah"),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header Banner & Logo Resmi
              ClipPath(
                clipper: _HeaderClipper(),
                child: Container(
                  width: double.infinity,
                  color: AppColors.primary,
                  padding: const EdgeInsets.only(bottom: 40, top: 12),
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFF00),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Image.asset(
                              'assets/images/logo_sahabat_ibu.jpeg',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  FluentIcons.leaf_two_24_filled,
                                  size: 48,
                                  color: AppColors.primary,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Bank Sampah Sahabat Ibu",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Mewujudkan Lingkungan Bersih & Berkelanjutan",
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.neutralLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Card Visi & Peran Kami
                    _buildSectionCard(
                      title: "Visi & Peran Kami",
                      icon: FluentIcons.target_24_regular,
                      child: const Text(
                        "Bank Sampah Sahabat Ibu merupakan unit bank sampah masyarakat sekaligus tempat belajar mengelola dan mendaur ulang sampah secara berkelanjutan.",
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.subtitle,
                          height: 1.5,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Card Layanan & Kegiatan
                    _buildSectionCard(
                      title: "Layanan & Kegiatan",
                      icon: FluentIcons.sparkle_24_regular,
                      child: Column(
                        children: [
                          _buildFeatureItem(
                            icon: FluentIcons.scales_24_regular,
                            title: "Penimbangan & Tabungan Sampah",
                            description:
                                "Menerima pemilahan sampah anorganik terpilah yang ditukar menjadi saldo tabungan warga.",
                          ),
                          const Divider(height: 20, color: AppColors.divider),
                          _buildFeatureItem(
                            icon: FluentIcons.book_open_24_regular,
                            title: "Pusat Edukasi & Pelatihan",
                            description:
                                "Pelatihan rutin pemilahan dari rumah, pembuatan kompos, serta kreasi daur ulang bernilai ekonomi.",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Card Cara Berpartisipasi
                    _buildSectionCard(
                      title: "Cara Berpartisipasi",
                      icon: FluentIcons.steps_24_regular,
                      child: Column(
                        children: [
                          _buildStepItem(
                            number: "1",
                            title: "Pilah Sampah dari Rumah",
                            subtitle:
                                "Pisahkan sampah organik, plastik, kertas, dan logam.",
                          ),
                          const SizedBox(height: 12),
                          _buildStepItem(
                            number: "2",
                            title: "Bawa saat Jadwal Operasional",
                            subtitle:
                                "Setorkan sampah terpilah sesuai jadwal penimbangan yang ditentukan.",
                          ),
                          const SizedBox(height: 12),
                          _buildStepItem(
                            number: "3",
                            title: "Dapatkan Manfaatnya",
                            subtitle:
                                "Tabungan bertambah dan ikuti sesi edukasi daur ulang.",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Card Jam Operasional
                    _buildSectionCard(
                      title: "Jam Operasional",
                      icon: FluentIcons.clock_24_regular,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTint,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              FluentIcons.calendar_clock_24_regular,
                              color: AppColors.primary,
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "Hanya buka jika ada jadwal penimbangan atau pelatihan khusus yang diumumkan.",
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Card FAQ
                    _buildSectionCard(
                      title: "Pertanyaan Sering Diajukan",
                      icon: FluentIcons.question_circle_24_regular,
                      child: const Column(
                        children: [
                          _FaqExpansionTile(
                            question: "Jenis sampah apa saja yang diterima?",
                            answer:
                                "Kami menerima sampah anorganik seperti plastik botol/gelas, kertas, kardus, minyak jelantah, dan logam/besi yang sudah bersih dan terpisah.",
                          ),
                          Divider(height: 1, color: AppColors.divider),
                          _FaqExpansionTile(
                            question: "Bagaimana cara mengikuti kegiatan pelatihan daur ulang?",
                            answer:
                                "Jadwal pelatihan daur ulang dan edukasi pengelolaan sampah akan diumumkan secara berkala melalui pengumuman aplikasi atau grup WhatsApp warga.",
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Tombol Hubungi WhatsApp
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _launchWhatsApp(context),
                        icon: const Icon(FluentIcons.chat_24_regular, size: 20),
                        label: const Text(
                          "Tanyakan Sesuatu via WhatsApp",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: AppColors.surfaceTint,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.subtitle,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepItem({
    required String number,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.subtitle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FaqExpansionTile extends StatelessWidget {
  final String question;
  final String answer;

  const _FaqExpansionTile({
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        title: Text(
          question,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.subtitle,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              answer,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.subtitle,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 25);

    final controlPoint = Offset(size.width / 2, size.height + 25);
    final endPoint = Offset(size.width, size.height - 25);

    path.quadraticBezierTo(
      controlPoint.dx,
      controlPoint.dy,
      endPoint.dx,
      endPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}