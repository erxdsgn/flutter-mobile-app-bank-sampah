import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_colors.dart';
import '../../services/api_service.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/skeleton_box.dart';
import '../../core/formatters.dart';
import '../auth/login_page.dart';
import 'about_page.dart';
import 'pusat_bantuan_page.dart';
import 'bank_account_page.dart';
import 'change_password_page.dart';
import 'personal_info_page.dart';

class ProfilePage extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const ProfilePage({super.key, this.onBackToHome});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoading = true;
  String _username = '';
  String? _avatarUrl;
  bool _notifikasiAktif = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  void _handleBackToHome() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedName = prefs.getString('nama_warga');
      final cachedAvatar = prefs.getString('avatar_url');

      try {
        final response = await ApiService.get('me');
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body)['data'];
          final freshAvatar = data['avatar_url'] as String?;
          final freshName = data['profil']?['nama'] as String?;

          final isNotifAktif = data['notifikasi_aktif'] ?? true;
          _notifikasiAktif = isNotifAktif == true || isNotifAktif == 1;

          if (freshAvatar != null && freshAvatar.isNotEmpty) {
            final fixedAvatar = ApiService.fixImageUrl(freshAvatar);
            await prefs.setString('avatar_url', fixedAvatar);
          } else {
            await prefs.remove('avatar_url');
          }
          if (freshName != null && freshName.isNotEmpty) {
            await prefs.setString('nama_warga', freshName.toUpperCase());
          }
        }
      } catch (e) {
        debugPrint('Error saat load /me: $e');
      }

      final updatedPrefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _username =
            updatedPrefs.getString('nama_warga') ??
            cachedName ??
            'WARGA BANK SAMPAH';
        _avatarUrl = updatedPrefs.getString('avatar_url') ?? cachedAvatar;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleNotifikasi(bool value) async {
    setState(() => _notifikasiAktif = value);

    try {
      final response = await ApiService.put(
        'update-notifikasi',
        body: jsonEncode({'notifikasi_aktif': value}),
      );

      if (response.statusCode != 200) {
        setState(() => _notifikasiAktif = !value);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan pengaturan notifikasi'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      setState(() => _notifikasiAktif = !value);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Koneksi error: $e"),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  String _getInitials(String name) {
    if (name.isEmpty || name == 'WARGA BANK SAMPAH') return 'W';

    final words = name.trim().split(RegExp(r'\s+'));

    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    } else if (words.isNotEmpty && words[0].isNotEmpty) {
      return words[0].length >= 2
          ? words[0].substring(0, 2).toUpperCase()
          : words[0][0].toUpperCase();
    }
    return 'W';
  }

  Future<void> _pickAndUploadAvatar(ImageSource source) async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );

    if (image == null) return;

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final uri = Uri.parse('${ApiService.baseUrl}/update-avatar');
      final request = http.MultipartRequest('POST', uri);

      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      request.files.add(
        await http.MultipartFile.fromPath('avatar', image.path),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rawAvatarUrl = data['avatar_url'];

        final newAvatarUrl = rawAvatarUrl != null
            ? ApiService.fixImageUrl(rawAvatarUrl.toString())
            : null;

        if (newAvatarUrl != null) {
          await prefs.setString('avatar_url', newAvatarUrl);
        }

        setState(() {
          _avatarUrl = newAvatarUrl;
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Foto profil berhasil diperbarui!"),
            backgroundColor: AppColors.primary,
          ),
        );
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Gagal mengunggah foto profil"),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Koneksi error: $e"),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  void _showAvatarSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                "Pilih Foto Profil",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildSourceOption(
                    icon: Icons.camera_alt_rounded,
                    label: "Kamera",
                    onTap: () {
                      Navigator.pop(context);
                      _pickAndUploadAvatar(ImageSource.camera);
                    },
                  ),
                  _buildSourceOption(
                    icon: Icons.photo_library_rounded,
                    label: "Galeri",
                    onTap: () {
                      Navigator.pop(context);
                      _pickAndUploadAvatar(ImageSource.gallery);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: AppColors.surfaceTint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: AppColors.primary),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shouldInterceptBack = widget.onBackToHome != null;

    return PopScope(
      canPop: !shouldInterceptBack,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && shouldInterceptBack) {
          _handleBackToHome();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceGrey,
        appBar: const PrimaryAppBar(
          title: "Profile",
          automaticallyImplyLeading: false,
        ),
        body: _isLoading
            ? _buildSkeleton()
            : SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle("Akun"),
                          _MenuCard(
                            icon: Icons.person_outline,
                            title: "Informasi Pribadi",
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PersonalInfoPage(),
                                ),
                              );
                              if (result == true) {
                                _loadProfileData();
                              }
                            },
                          ),
                          _MenuCard(
                            icon: Icons.account_balance_outlined,
                            title: "Rekening Bank & E-Wallet",
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const BankAccountPage(),
                                ),
                              );
                              if (result == true) {
                                _loadProfileData();
                              }
                            },
                          ),
                          _MenuCard(
                            icon: Icons.lock_outline,
                            title: "Password",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ChangePasswordPage(),
                                ),
                              );
                            },
                          ),
                          _MenuCard(
                            icon: Icons.notifications_none,
                            title: "Notifikasi",
                            trailing: Switch(
                              value: _notifikasiAktif,
                              onChanged: _toggleNotifikasi,
                              activeColor: Colors.white,
                              activeTrackColor: AppColors.primary,
                              inactiveThumbColor: Colors.white,
                              inactiveTrackColor: AppColors.border,
                              trackOutlineColor:
                                  WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return AppColors.primary;
                                }
                                return AppColors.border;
                              }),
                            ),
                            onTap: () {
                              _toggleNotifikasi(!_notifikasiAktif);
                            },
                          ),
                          const SizedBox(height: 20),
                          _buildSectionTitle("Preferensi"),
                          _MenuCard(
                            icon: FluentIcons.info_24_regular,
                            title: "Tentang Kami",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AboutPage(),
                                ),
                              );
                            },
                          ),
                          _MenuCard(
                            icon: FluentIcons.question_circle_24_regular,
                            title: "Bantuan",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PusatBantuanPage(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 12),
                          _MenuCard(
                            icon: Icons.logout,
                            title: "Keluar",
                            titleColor: AppColors.danger,
                            iconColor: AppColors.danger,
                            iconBgColor:
                                AppColors.danger.withValues(alpha: 0.08),
                            onTap: () {
                              _showLogoutDialog(context);
                            },
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  // ======================= HEADER MODERN (FIXED) =======================
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -40,
            right: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                          image: _avatarUrl != null && _avatarUrl!.isNotEmpty
                              ? DecorationImage(
                                  image: NetworkImage(
                                    ApiService.fixImageUrl(_avatarUrl!),
                                  ),
                                  fit: BoxFit.cover,
                                  onError: (exception, stackTrace) {
                                    debugPrint(
                                      'Gagal memuat gambar: $exception',
                                    );
                                  },
                                )
                              : null,
                        ),
                        child: _avatarUrl == null || _avatarUrl!.isEmpty
                            ? Center(
                                child: Text(
                                  _getInitials(_username),
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _showAvatarSourceDialog,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primaryDark,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      Formatters.formatNamaRingkas(
                        _username,
                        maxCharLimit: 26,
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Nasabah Bank Sampah Sahabat Ibu",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12, top: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: AppColors.muted,
        ),
      ),
    );
  }

  // ======================= SKELETON =======================
  Widget _buildSkeleton() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 28, top: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: const Column(
              children: [
                SkeletonBox(width: 104, height: 104, borderRadius: 52),
                SizedBox(height: 16),
                SkeletonBox(width: 150, height: 22),
                SizedBox(height: 10),
                SkeletonBox(width: 200, height: 18, borderRadius: 20),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 60, height: 14),
                const SizedBox(height: 12),
                _buildSkeletonMenu(),
                _buildSkeletonMenu(),
                _buildSkeletonMenu(),
                _buildSkeletonMenu(),
                const SizedBox(height: 20),
                const SkeletonBox(width: 80, height: 14),
                const SizedBox(height: 12),
                _buildSkeletonMenu(),
                _buildSkeletonMenu(),
                _buildSkeletonMenu(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonMenu() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const SkeletonBox(width: 44, height: 44, borderRadius: 12),
          const SizedBox(width: 16),
          const Expanded(
            child: SkeletonBox(width: double.infinity, height: 16),
          ),
          const SizedBox(width: 16),
          const SkeletonBox(width: 20, height: 20, borderRadius: 4),
        ],
      ),
    );
  }

  // ======================= MENU CARD MODERN =======================
  Widget _MenuCard({
    required IconData icon,
    required String title,
    Widget? trailing,
    required VoidCallback onTap,
    Color? titleColor,
    Color? iconColor,
    Color? iconBgColor,
  }) {
    final effectiveIconColor = iconColor ?? AppColors.primary;
    final effectiveIconBg = iconBgColor ?? AppColors.primarySoft;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: effectiveIconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: effectiveIconColor, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? AppColors.textDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                trailing ??
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.muted,
                      size: 24,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Konfirmasi Logout",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppColors.textDark,
          ),
        ),
        content: const Text(
          "Apakah Anda yakin ingin keluar?",
          style: TextStyle(fontSize: 14, color: AppColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Batal",
              style: TextStyle(color: AppColors.muted),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ApiService.post('logout', body: jsonEncode({}));
              } catch (_) {}

              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();

              if (!context.mounted) return;
              Navigator.pop(context);

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text("Keluar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}