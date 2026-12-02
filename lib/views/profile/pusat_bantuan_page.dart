import 'package:gemi/services/api_service.dart';
import 'package:gemi/services/pengaduan_service.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/app_colors.dart';
import '../../../../widgets/primary_app_bar.dart';
import '../pengaduan/riwayat_pengaduan_page.dart';
import 'about_page.dart';

class PusatBantuanPage extends StatelessWidget {
  final PengaduanService? pengaduanService;

  const PusatBantuanPage({
    super.key,
    this.pengaduanService,
  });

  Future<PengaduanService?> _resolvePengaduanService() async {
    if (pengaduanService != null) {
      return pengaduanService;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = (prefs.getString('auth_token') ?? '').trim();

    if (token.isEmpty) {
      return null;
    }

    return PengaduanService(
      baseUrl: ApiService.baseUrl,
      token: token,
    );
  }

  Future<void> _launchURL(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka aplikasi terkait'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka tautan: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _openPengaduanPage(BuildContext context) async {
    final service = await _resolvePengaduanService();
    if (!context.mounted) return;

    if (service == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi berakhir, silakan login ulang.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RiwayatPengaduanPage(service: service),
      ),
    );
  }

  void _showWorkingHours(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Waktu Operasional",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 24),
              _InfoRow(
                icon: FluentIcons.call_24_regular,
                title: "Telepon",
                subtitle: "Setiap hari: 24/7",
              ),
              const SizedBox(height: 16),
              _InfoRow(
                icon: FluentIcons.mail_24_regular,
                title: "Kirim e-mail",
                subtitle: "Setiap hari: 24/7",
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Oke",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const PrimaryAppBar(title: "Tanya Gemi"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 28),

            // Ilustrasi Megaphone
            Container(
              width: 160,
              height: 160,
              decoration: const BoxDecoration(
                color: Color(0xFFEEF6F1),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  FluentIcons.megaphone_24_filled,
                  size: 72,
                  color: AppColors.primary,
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "Tanya Gemi",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Hubungi Tanya Gemi untuk bantuan masalah atau berikan masukan. Kami menghargai setiap masukan.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.muted,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 36),

            // Hubungi Kami + Jam Kerja
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Hubungi Kami",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                InkWell(
                  onTap: () => _showWorkingHours(context),
                  child: const Text(
                    "Jam Kerja",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Tiga Tombol Aksi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _ActionButton(
                  icon: FluentIcons.call_24_regular,
                  label: "Telepon",
                  onTap: () => _launchURL(context, "tel:+6282141055879"),
                ),
                _ActionButton(
                  icon: FluentIcons.mail_24_regular,
                  label: "Kirim e-mail",
                  onTap: () => _launchURL(context, "mailto:gemiotps@gmail.com"),
                ),
                _ActionButton(
                  icon: FluentIcons.chat_24_regular,
                  label: "Chat kami",
                  onTap: () => _launchURL(context, "https://wa.me/6282141055879"),
                ),
              ],
            ),

            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 8),

            // Menu Footer 1: Menuju Halaman FAQ (Tentang Gemi)
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AboutPage(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(10),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                child: Row(
                  children: [
                    Icon(
                      FluentIcons.person_support_24_regular,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Tentang Gemi (FAQ)",
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Icon(
                      FluentIcons.chevron_right_16_regular,
                      color: AppColors.muted,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),

            // Menu Footer 2: Langsung menuju Halaman Riwayat & Pengaduan
            InkWell(
              onTap: () => _openPengaduanPage(context),
              borderRadius: BorderRadius.circular(10),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                child: Row(
                  children: [
                    Icon(
                      FluentIcons.chat_warning_24_regular,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Ajukan Pengaduan",
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    Icon(
                      FluentIcons.chevron_right_16_regular,
                      color: AppColors.muted,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _ActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 26),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _InfoRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: Color(0xFFEEF6F1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}