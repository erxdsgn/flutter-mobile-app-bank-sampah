import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/app_colors.dart';
import '../../../../widgets/primary_app_bar.dart';
import '../../../../widgets/skeleton_box.dart';

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({
    required this.question,
    required this.answer,
  });
}

class _FaqCategory {
  final String title;
  final IconData icon;
  final List<_FaqItem> items;

  const _FaqCategory({
    required this.title,
    required this.icon,
    required this.items,
  });
}

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isLoading = true;

  final Set<String> _expandedQuestions = {'Tentang Gemi APP-0'};

  // Ganti path logo dan nomor WhatsApp Admin di sini
  static const String _logoAssetPath = 'assets/images/icon-app.png';
  static const String _adminWhatsAppNumber = '6282141055879';

  static const List<_FaqCategory> _faqData = [
    _FaqCategory(
      title: "Tentang Gemi APP",
      icon: FluentIcons.leaf_two_24_regular,
      items: [
        _FaqItem(
          question: "Apa itu Gemi APP?",
          answer:
              "Gemi adalah platform digital pengelolaan sampah rumah tangga yang membantu masyarakat memilah, menyetor, dan menabung sampah terpilah menjadi saldo bernilai ekonomi demi lingkungan yang lebih bersih.",
        ),
        _FaqItem(
          question: "Kapan jadwal operasional penimbangan sampah?",
          answer:
              "Jadwal operasional penimbangan dan pengumpulan sampah mengikuti jadwal resmi yang tertera pada fitur Penjadwalan di dalam aplikasi. Pastikan Anda memeriksa jadwal sesuai kelompok domisili Anda.",
        ),
        _FaqItem(
          question: "Jenis sampah apa saja yang diterima?",
          answer:
              "Kami menerima sampah anorganik terpilah dalam kondisi bersih dan kering:\n"
              "• Plastik (botol PET, gelas plastik, jerigen, ember).\n"
              "• Kertas & Kardus (kardus bekas, kertas HVS, koran, majalah).\n"
              "• Logam (kaleng minuman, besi, aluminium, tembaga).\n"
              "• Botol kaca bersih & minyak jelantah (kemasan tertutup).",
        ),
        _FaqItem(
          question: "Layanan apa saja yang disediakan Gemi APP?",
          answer:
              "1. Penimbangan dan pencatatan setoran sampah secara digital.\n"
              "2. Tabungan saldo hasil setoran sampah yang transparan.\n"
              "3. Pengolahan produk daur ulang bernilai jual.\n"
              "4. Edukasi pemilahan sampah rumah tangga dan kegiatan lingkungan berkala.",
        ),
      ],
    ),
    _FaqCategory(
      title: "Setor & Pencairan Saldo",
      icon: FluentIcons.wallet_credit_card_24_regular,
      items: [
        _FaqItem(
          question: "Bagaimana cara menyetor sampah?",
          answer:
              "1. Pilah sampah anorganik dari sampah organik/basah.\n"
              "2. Pastikan sampah dalam keadaan bersih dan kering.\n"
              "3. Cek jadwal setoran kelompok Anda melalui fitur Penjadwalan di aplikasi.\n"
              "4. Bawa sampah ke titik kumpul/lokasi penimbangan Bank Sampah Sahabat Ibu.\n"
              "5. Petugas akan menimbang dan menginput berat sampah sehingga saldo otomatis masuk ke akun Anda.",
        ),
        _FaqItem(
          question: "Bagaimana proses pencairan saldo tabungan?",
          answer:
              "Pencairan saldo tabungan dilakukan satu kali dalam setahun oleh pihak Bank Sampah Sahabat Ibu sesuai periode pencairan yang telah ditentukan. Saldo yang dicairkan disesuaikan dengan total akumulasi tabungan sampah Anda pada akun.",
        ),
        _FaqItem(
          question: "Sampah apa saja yang tidak boleh disetor?",
          answer:
              "Nasabah dilarang menyetorkan sampah organik/basah (sisa makanan), sampah medis, popok sekali pakai, tisu bekas, serta limbah B3 (baterai bekas, lampu neon, pecahan kaca tajam tidak terbungkus).",
        ),
      ],
    ),
    _FaqCategory(
      title: "Akun & Kelompok Nasabah",
      icon: FluentIcons.person_24_regular,
      items: [
        _FaqItem(
          question: "Bagaimana aturan pemilihan kelompok nasabah?",
          answer:
              "Pemilihan kelompok nasabah ditentukan berdasarkan alamat domisili tempat tinggal Anda, yaitu kelompok Perumahan atau Luar Perumahan. Pemilihan kelompok ini digunakan untuk menyesuaikan jadwal penimbangan dan pengangkutan sampah.",
        ),
        _FaqItem(
          question: "Bagaimana cara menjadi nasabah?",
          answer:
              "Daftar langsung melalui menu Registrasi di aplikasi dengan mengisi nama lengkap, username, email aktif, nomor WhatsApp, alamat domisili, serta memilih kelompok sesuai tempat tinggal Anda.",
        ),
        _FaqItem(
          question: "Bagaimana cara memperbarui data profil atau password?",
          answer:
              "Masuk ke menu Profil, lalu pilih 'Informasi Pribadi' untuk mengubah data diri atau 'Ubah Password' untuk memperbarui kata sandi akun Anda.",
        ),
      ],
    ),
    _FaqCategory(
      title: "Keamanan Akun",
      icon: FluentIcons.shield_checkmark_24_regular,
      items: [
        _FaqItem(
          question: "Apakah data pribadi saya aman?",
          answer:
              "Ya, seluruh data pribadi dan riwayat transaksi Anda disimpan secara aman pada sistem kami dan hanya digunakan untuk keperluan operasional layanan Gemi APP.",
        ),
        _FaqItem(
          question: "Apakah catatan saldo bisa berubah tanpa transaksi?",
          answer:
              "Tidak. Setiap penambahan saldo dari penimbangan maupun pencairan tahunan tercatat secara otomatis dan transparan di riwayat transaksi aplikasi Anda.",
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<_FaqCategory> _getFilteredFaqData(String searchQuery) {
    if (searchQuery.trim().isEmpty) return _faqData;
    final query = searchQuery.toLowerCase();

    return _faqData
        .map((category) {
          final matchedItems = category.items.where((item) {
            return item.question.toLowerCase().contains(query) ||
                item.answer.toLowerCase().contains(query);
          }).toList();

          return _FaqCategory(
            title: category.title,
            icon: category.icon,
            items: matchedItems,
          );
        })
        .where((category) => category.items.isNotEmpty)
        .toList();
  }

  void _toggleQuestion(String key) {
    setState(() {
      if (_expandedQuestions.contains(key)) {
        _expandedQuestions.remove(key);
      } else {
        _expandedQuestions.add(key);
      }
    });
  }

  Future<void> _contactAdminWhatsApp() async {
    const message =
        "Halo Admin Bank Sampah Sahabat Ibu, saya ingin bertanya terkait layanan aplikasi.";
    final uri = Uri.parse(
      "https://wa.me/$_adminWhatsAppNumber?text=${Uri.encodeComponent(message)}",
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        _copyAdminFallback();
      }
    } catch (_) {
      if (mounted) _copyAdminFallback();
    }
  }

  void _copyAdminFallback() {
    Clipboard.setData(const ClipboardData(text: "+$_adminWhatsAppNumber"));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Nomor WhatsApp Admin disalin ke clipboard"),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget _buildBrandHeaderCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 54,
            height: 54,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                _logoAssetPath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    FluentIcons.image_24_regular,
                    color: AppColors.primary,
                    size: 26,
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  " Gemi APP",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Kelola sampah rumah tangga terpilah menjadi tabungan bernilai ekonomi untuk lingkungan yang bersih.",
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _searchController,
      builder: (context, value, _) {
        return TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          textInputAction: TextInputAction.search,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textDark,
          ),
          decoration: InputDecoration(
            hintText: "Cari pertanyaan...",
            hintStyle: const TextStyle(
              color: AppColors.muted,
              fontSize: 13.5,
            ),
            isDense: true,
            prefixIcon: const Icon(
              FluentIcons.search_24_regular,
              color: AppColors.muted,
              size: 20,
            ),
            suffixIcon: value.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      FluentIcons.dismiss_circle_24_filled,
                      color: AppColors.muted,
                      size: 18,
                    ),
                    onPressed: () {
                      _searchController.clear();
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 13,
              horizontal: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.border.withValues(alpha: 0.6),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuestionAccordion({
    required String itemKey,
    required _FaqItem item,
    required bool isSearching,
    required bool isLast,
  }) {
    final isExpanded = _expandedQuestions.contains(itemKey) || isSearching;

    return Container(
      decoration: BoxDecoration(
        color: isExpanded
            ? AppColors.primary.withValues(alpha: 0.03)
            : Colors.white,
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _toggleQuestion(itemKey),
              splashColor: AppColors.primary.withValues(alpha: 0.08),
              highlightColor: AppColors.primary.withValues(alpha: 0.04),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.question,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight:
                              isExpanded ? FontWeight.w600 : FontWeight.w500,
                          color: isExpanded
                              ? AppColors.primary
                              : AppColors.textDark,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        FluentIcons.chevron_down_16_regular,
                        size: 16,
                        color: isExpanded ? AppColors.primary : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceGrey,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  item.answer,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textDark,
                    height: 1.55,
                  ),
                ),
              ),
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  // Kartu "Masih butuh bantuan?" di bagian paling bawah
  Widget _buildNeedHelpCard() {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  FluentIcons.headset_24_regular,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Masih butuh bantuan?",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Hubungi pengurus Bank Sampah Sahabat Ibu jika pertanyaanmu belum terjawab.",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _contactAdminWhatsApp,
              icon: const Icon(
                FluentIcons.chat_24_regular,
                size: 18,
                color: Colors.white,
              ),
              label: const Text(
                "Hubungi Admin via WhatsApp",
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(title: "Tentang Kami"),
      body: _isLoading
          ? _buildSkeleton()
          : SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      children: [
                        _buildBrandHeaderCard(),
                        _buildSearchBar(),
                      ],
                    ),
                  ),

                  // 2. Daftar FAQ + Kartu "Masih butuh bantuan?" di paling bawah
                  Expanded(
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, textValue, _) {
                        final searchQuery = textValue.text;
                        final isSearching = searchQuery.trim().isNotEmpty;
                        final categories = _getFilteredFaqData(searchQuery);
                        final totalTopics = categories.fold<int>(
                          0,
                          (sum, c) => sum + c.items.length,
                        );

                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          children: [
                            // Header Seksi FAQ
                            Row(
                              children: [
                                const Icon(
                                  FluentIcons.chat_help_20_regular,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  "Pusat Bantuan (FAQ)",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  "$totalTopics topik",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            if (categories.isEmpty)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 36),
                                child: Column(
                                  children: [
                                    Icon(
                                      FluentIcons.search_info_24_regular,
                                      size: 42,
                                      color: AppColors.muted
                                          .withValues(alpha: 0.6),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      "Pertanyaan tidak ditemukan",
                                      style: TextStyle(
                                        color: AppColors.textDark,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      "Coba kata kunci lain seperti jadwal, kelompok, atau saldo",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              ...List.generate(categories.length, (catIdx) {
                                final category = categories[catIdx];

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: AppColors.border
                                          .withValues(alpha: 0.55),
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.02),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(13.5),
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                        dividerColor: Colors.transparent,
                                        splashColor: AppColors.primary
                                            .withValues(alpha: 0.06),
                                        highlightColor: AppColors.primary
                                            .withValues(alpha: 0.03),
                                      ),
                                      child: ExpansionTile(
                                        key: PageStorageKey<String>(
                                          '${category.title}_$isSearching',
                                        ),
                                        initiallyExpanded:
                                            isSearching || catIdx == 0,
                                        shape: const Border(),
                                        collapsedShape: const Border(),
                                        tilePadding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 4,
                                        ),
                                        iconColor: AppColors.primary,
                                        collapsedIconColor: AppColors.muted,
                                        trailing: const Icon(
                                          FluentIcons.chevron_down_20_regular,
                                          size: 18,
                                        ),
                                        leading: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            category.icon,
                                            color: AppColors.primary,
                                            size: 20,
                                          ),
                                        ),
                                        title: Text(
                                          category.title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        subtitle: Text(
                                          "${category.items.length} pertanyaan",
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                        children: [
                                          Divider(
                                            height: 1,
                                            color: AppColors.border
                                                .withValues(alpha: 0.45),
                                          ),
                                          ...List.generate(
                                              category.items.length, (itemIdx) {
                                            final item =
                                                category.items[itemIdx];
                                            final itemKey =
                                                "${category.title}-$itemIdx";
                                            return _buildQuestionAccordion(
                                              itemKey: itemKey,
                                              item: item,
                                              isSearching: isSearching,
                                              isLast: itemIdx ==
                                                  category.items.length - 1,
                                            );
                                          }),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),

                            // Kartu "Masih butuh bantuan?" di paling bawah
                            _buildNeedHelpCard(),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSkeleton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
            ),
            child: const Row(
              children: [
                SkeletonBox(width: 54, height: 54, borderRadius: 14),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 150, height: 16),
                      SizedBox(height: 8),
                      SkeletonBox(width: double.infinity, height: 28),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SkeletonBox(width: double.infinity, height: 48, borderRadius: 12),
          const SizedBox(height: 16),
          ...List.generate(
            4,
            (_) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
              ),
              child: const Row(
                children: [
                  SkeletonBox(width: 36, height: 36, borderRadius: 10),
                  SizedBox(width: 14),
                  Expanded(child: SkeletonBox(width: double.infinity, height: 16)),
                  SizedBox(width: 14),
                  SkeletonBox(width: 20, height: 20, borderRadius: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}