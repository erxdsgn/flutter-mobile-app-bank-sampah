import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/app_colors.dart';
import '../../../../services/api_service.dart';
import '../../../../services/pengaduan_service.dart';
import '../../../../widgets/primary_app_bar.dart';
import '../pengaduan/riwayat_pengaduan_page.dart';
import 'tentang_bank_sampah_page.dart';

class HelpCenterPage extends StatelessWidget {
  final PengaduanService? pengaduanService;

  const HelpCenterPage({super.key, this.pengaduanService});

  Future<PengaduanService?> _resolvePengaduanService() async {
    if (pengaduanService != null) {
      return pengaduanService;
    }

    final prefs = await SharedPreferences.getInstance();
    const tokenKeys = [
      'auth_token',
      'token',
      'access_token',
      'token_warga',
      'bearer_token',
    ];

    String token = '';
    for (final key in tokenKeys) {
      final value = prefs.getString(key);
      if (value != null && value.trim().isNotEmpty) {
        token = value.trim();
        break;
      }
    }

    if (token.isEmpty) {
      return null;
    }

    return PengaduanService(baseUrl: ApiService.baseUrl, token: token);
  }

  Future<void> _launchURL(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    final LaunchMode mode = url.startsWith('mailto:')
        ? LaunchMode.platformDefault
        : LaunchMode.externalApplication;

    try {
      final bool launched = await launchUrl(uri, mode: mode);
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak bisa membuka tautan: $url'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak bisa membuka tautan: $url'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _bukaPengaduan(BuildContext context) async {
    final service = await _resolvePengaduanService();
    if (!context.mounted) return;

    if (service == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login ulang untuk mengakses pengaduan.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RiwayatPengaduanPage(service: service)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(title: "Pusat Bantuan"),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              ClipPath(
                clipper: _HeaderClipper(),
                child: Container(
                  width: double.infinity,
                  color: AppColors.primary,
                  padding: const EdgeInsets.only(bottom: 35, top: 10),
                  child: Center(
                    child: SizedBox(
                      height: 170,
                      child: Image.asset(
                        'assets/images/cs.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            FluentIcons.headset_24_regular,
                            size: 96,
                            color: Colors.white,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Semua Topik",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _TopicCard(
                      icon: FluentIcons.chat_help_24_regular,
                      title: "Ajukan Pengaduan",
                      subtitle: "Sampaikan kendala transaksi, penimbangan, atau layanan Bank Sampah di sini",
                      onTap: () => _bukaPengaduan(context),
                    ),
                    const SizedBox(height: 12),

                    _TopicCard(
                      icon: FluentIcons.info_24_regular,
                      title: "Tentang Bank Sampah Sahabat Ibu",
                      subtitle: "Dapatkan informasi dan pertanyaan yang sering diajukan oleh masyarakat",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TentangBankSampahPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Hubungi Kami",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          _ContactItem(
                            icon: FontAwesomeIcons.whatsapp,
                            iconBgColor: const Color(0xFFE8F8ED),
                            iconColor: const Color(0xFF25D366),
                            title: "WhatsApp",
                            subtitle: "+62 821-4105-5879",
                            onTap: () => _launchURL(
                              context,
                              "https://wa.me/6282141055879",
                            ),
                          ),
                          const Divider(
                            height: 1,
                            indent: 66,
                            endIndent: 16,
                            color: AppColors.divider,
                          ),
                          _ContactItem(
                            icon: FontAwesomeIcons.instagram,
                            iconBgColor: const Color(0xFFFDF0F5),
                            iconColor: const Color(0xFFE1306C),
                            title: "Instagram",
                            subtitle: "@banksampah_sahabatibu",
                            onTap: () => _launchURL(
                              context,
                              "https://www.instagram.com/banksampah_sahabatibu",
                            ),
                          ),
                          const Divider(
                            height: 1,
                            indent: 66,
                            endIndent: 16,
                            color: AppColors.divider,
                          ),
                          _ContactItem(
                            icon: FontAwesomeIcons.tiktok,
                            iconBgColor: AppColors.neutralLight,
                            iconColor: AppColors.text,
                            title: "Tiktok",
                            subtitle: "@ganeza.evy",
                            onTap: () => _launchURL(
                              context,
                              "https://www.tiktok.com/@ganeza.evy",
                            ),
                          ),
                          const Divider(
                            height: 1,
                            indent: 66,
                            endIndent: 16,
                            color: AppColors.divider,
                          ),
                          _ContactItem(
                            icon: FluentIcons.mail_24_regular,
                            iconBgColor: const Color(0xFFFFECEE),
                            iconColor: AppColors.danger,
                            title: "Email",
                            subtitle: "sahabatibu.contact@gmail.com",
                            onTap: () => _launchURL(
                              context,
                              "mailto:sahabatibu.contact@gmail.com",
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _TopicCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.subtitle,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              FluentIcons.chevron_right_24_regular,
              color: AppColors.subtitle,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _ContactItem({
    required dynamic icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: CircleAvatar(
        radius: 19,
        backgroundColor: iconBgColor,
        child: icon is IconData
            ? Icon(icon, color: iconColor, size: 18)
            : FaIcon(icon, color: iconColor, size: 16),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 11, color: AppColors.subtitle),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.text,
        ),
      ),
      trailing: const Icon(
        FluentIcons.chevron_right_20_regular,
        color: AppColors.hint,
        size: 18,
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
