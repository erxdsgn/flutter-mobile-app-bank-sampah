import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_colors.dart';
import '../../../../widgets/primary_app_bar.dart';
import '../../../../widgets/skeleton_box.dart';
import '../../models/about_model.dart';
import '../profile/about-detail_page.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  static List<FaqCategory> faqData = [
    FaqCategory(
      title: "Bank Sampah",
      items: [
        FaqItem(
          question: "Apa itu Bank Sampah Sahadat Ibu?",
          answer:
              "Bank Sampah Sahadat Ibu adalah platform digital yang membantu Anda mengelola sampah rumah tangga menjadi rupiah. Kami mengedukasi masyarakat untuk memilah sampah dan menabungnya, sehingga lingkungan menjadi bersih sekaligus menambah penghasilan.",
          relatedArticle: "Mengenal Bank Sampah Sahadat Ibu",
        ),
        FaqItem(
          question: "Bagimana cara setor sampah?",
          answer:
              "1. Pilah sampah Anda (plastik, kertas, kaleng) dari sampah organik.\n2. Pastikan sampah dalam keadaan bersih dan kering.\n3. Bawa sampah ke lokasi Bank Sampah Sahabat Ibu.\n4. Admin Bank Sampah akan menimbang dan menginput data setoran Anda ke sistem.\n5. Saldo akan otomatis masuk ke akun aplikasi Anda.\n6. Noted: Perhatikan Jadwal Setoran setiap kelompok ( Kelompok A atau B)",
        ),
        FaqItem(
          question: "Bagaimana cara menjadi nasabah?",
          answer:
              "Cukup daftar melalui aplikasi ini dengan mengisi data diri yang valid. Setelah melakukan registrasi dan akun terverifikasi oleh admin, Anda sudah resmi menjadi nasabah dan bisa mulai menyetor sampah.",
        ),
        FaqItem(
          question: "Bagaimana proses pencairan saldo?",
          answer:
              "Pencairan saldo dapat dilakukan setiap satu tahun sekali pada saat bulan Ramadhan. Saldo minimal yang dapat dicairkan adalah Rp 10.000. Proses transfer akan diproses oleh admin maksimal 2x24 jam kerja ke rekening bank atau e-wallet yang terdaftar.",
        ),
        FaqItem(
          question: "Layanan apa saja yang disediakan Bank Sampah Sahabat Ibu?",
          answer:
              "Kami menyediakan layanan:\n1. Penimbangan dan setoran sampah.\n2. Pengolahan produk daur ulang dan siap jual seperti tas dari tutup botol, kotak tisu, dll. semua produk bisa dilihat di halaman produk daur ulang.\n3. Edukasi pengelolaan sampah (kompos, kerajinan, dll).\n4. Menghadirkan Event menarik bank sampah paling lama 3 bulan sekali.\n5. Tabungan Bank Sampah.",
        ),
      ],
    ),
    FaqCategory(
      title: "Akun Nasabah",
      items: [
        FaqItem(
          question: "Bagaimana cara mendaftar akun?",
          answer:
              "Unduh aplikasi, pilih menu 'Daftar', lalu isi data diri seperti Nama, NIK, WhatsApp, Email, Anggota Keluarga, Password, Alamat serta Anggota Kelompok. Setelah registrasi berhasil, Anda bisa langsung login dan melengkapi profil Anda.",
        ),
        FaqItem(
          question: "Apa saja syarat menjadi nasabah?",
          answer:
              "Syarat menjadi nasabah:\n1. Warga Negara Indonesia (memiliki KTP/NIK).\n2. Berdomisili di area jangkauan layanan Bank Sampah Sahadat Ibu.\n3. Memiliki nomor WhatsApp dan email aktif.\n4. Menyetujui syarat dan ketentuan yang berlaku.",
        ),
        FaqItem(
          question: "Data apa saja yang harus diinputkan?",
          answer:
              "Saat mendaftar, Anda wajib mengisi:\n- Nama Lengkap (sesuai KTP)\n- NIK (Nomor Induk Kependudukan)\n- Nomor WhatsApp aktif\n- Alamat lengkap (domisili)\n- Email aktif\n- Password yang aman\n- Jumlah anggota keluarga.\n- Selanjutnya data yang perlu dilengkapi setelah nasabah berhasil login adalah, E-Wallet/Rekening aktif, Jenis kelompok (A atau B)",
        ),
        FaqItem(
          question: "Apa yang boleh dan tidak boleh dilakukan nasabah?",
          answer:
              "Yang BOLEH: Memilah sampah dengan benar, menyetor sampah sesuai jadwal, dan menjaga kebersihan lingkungan.\n\nYang TIDAK BOLEH: Menyetor sampah medis/B3 (baterai, masker, popok), menyetor sampah basah/organik, memalsukan data profil, atau memindahtangankan akun ke orang lain tanpa izin admin.",
        ),
        FaqItem(
          question: "Bagaimana jika ada nasabah yang tidak aktif setor sampah?",
          answer:
              "Bagi nasabah yang tidak aktif atau jarang menyetorkan sampah dalam 3 - 6 Bulan, maka akan dianggap tidak aktif dan akun otomatis terhapus. Dan jika ingin mengaktifkan kembali, nasabah disarankan untuk mendaftar ulang sebagai nasabah baru.",
        ),
        FaqItem(
          question: "Bagaimana jika nasabah lupa password?",
          answer:
              "Klik tombol 'Lupa Password' di halaman Login. Masukkan email yang terdaftar. Anda akan menerima kode OTP atau tautan untuk mengatur ulang password baru.\n Jika hanya ingin mengganti password (masih ingat) nasabah bisa langsung mengunjungi menu profile lalu menu Password setelah itu nasabah bisa melakukan perubahan password ",
        ),
      ],
    ),
    FaqCategory(
      title: "Keamanan Akun",
      items: [
        FaqItem(
          question: "Apakah data saya aman?",
          answer:
              "Ya, sangat aman. Data pribadi Anda (NIK, alamat, nomor HP, dll) dienkripsi dan disimpan di server yang aman. Kami berkomitmen untuk tidak menyalahgunakan data Anda sesuai dengan Undang-Undang Perlindungan Data Pribadi (UU PDP).",
        ),
        FaqItem(
          question: "Bagaimana jika akun saya diretas?",
          answer:
              "Segera hubungi admin melalui menu 'Bantuan' di aplikasi. Kami akan membekukan akun sementara untuk mencegah kerugian lebih lanjut, lalu memandu Anda untuk memulihkan akun dengan verifikasi data diri.",
        ),
        FaqItem(
          question: "Apakah data saldo saya bisa dimanipulasi?",
          answer:
              "Tidak. Semua transaksi setoran dan pencairan saldo dicatat secara sistem oleh petugas dan admin. Riwayat transaksi di aplikasi Anda bersifat real-time dan sesuai dengan catatan server kami.",
        ),
      ],
    ),
  ];

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FaqCategory> get _filteredFaqData {
    if (_searchQuery.trim().isEmpty) return AboutPage.faqData;
    final query = _searchQuery.toLowerCase();

    return AboutPage.faqData
        .map((category) {
          final matchedItems = category.items.where((item) {
            return item.question.toLowerCase().contains(query) ||
                item.answer.toLowerCase().contains(query);
          }).toList();

          return FaqCategory(title: category.title, items: matchedItems);
        })
        .where((category) => category.items.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _filteredFaqData;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const PrimaryAppBar(title: "Tentang Kami"),
      body: _isLoading
          ? _buildSkeleton()
          : Column(
              children: [
                const SizedBox(height: 16),

                // search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF6F1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: "Cari pertanyaanmu",
                        hintStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
                        border: InputBorder.none,
                        icon: const Icon(
                          FluentIcons.search_24_regular,
                          color: AppColors.muted,
                          size: 20,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  FluentIcons.dismiss_circle_24_regular,
                                  color: AppColors.muted,
                                  size: 18,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // breadcrumb
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text("FAQ", style: TextStyle(fontSize: 12, color: AppColors.muted)),
                      SizedBox(width: 4),
                      Icon(
                        FluentIcons.chevron_right_16_regular,
                        size: 14,
                        color: AppColors.muted,
                      ),
                      SizedBox(width: 4),
                      Text("Tentang Kami", style: TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // list faq
                Expanded(
                  child: categories.isEmpty
                      ? const Center(
                          child: Text(
                            "Pertanyaan tidak ditemukan",
                            style: TextStyle(color: AppColors.muted, fontSize: 14),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: categories.length,
                          itemBuilder: (context, index) {
                            final category = categories[index];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: AppColors.border.withValues(alpha: 0.5),
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Theme(
                                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  initiallyExpanded: _searchQuery.isNotEmpty,
                                  iconColor: AppColors.primary,
                                  collapsedIconColor: AppColors.muted,
                                  leading: Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      FluentIcons.text_bullet_list_ltr_24_regular,
                                      color: Colors.white,
                                      size: 18,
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
                                  children: category.items.map((faqItem) {
                                    return Column(
                                      children: [
                                        const Divider(height: 1, color: Color(0xFFEEEEEE)),
                                        ListTile(
                                          title: Text(
                                            faqItem.question,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppColors.textDark,
                                            ),
                                          ),
                                          trailing: const Icon(
                                            FluentIcons.chevron_right_16_regular,
                                            size: 16,
                                            color: AppColors.muted,
                                          ),
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => FaqDetailPage(faqItem: faqItem),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildSkeleton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: double.infinity, height: 48, borderRadius: 10),
          const SizedBox(height: 16),
          const SkeletonBox(width: 140, height: 14),
          const SizedBox(height: 16),
          ...List.generate(
            3,
            (_) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
              ),
              child: const Row(
                children: [
                  SkeletonBox(width: 32, height: 32, borderRadius: 8),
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