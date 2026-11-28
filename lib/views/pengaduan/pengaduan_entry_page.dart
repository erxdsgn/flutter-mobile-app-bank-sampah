import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/pengaduan_service.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/skeleton_box.dart';
import 'form_pengaduan_page.dart';
import 'riwayat_pengaduan_page.dart';

class PengaduanEntryPage extends StatefulWidget {
  final PengaduanService service;

  const PengaduanEntryPage({super.key, required this.service});

  @override
  State<PengaduanEntryPage> createState() => _PengaduanEntryPageState();
}

class _PengaduanEntryPageState extends State<PengaduanEntryPage> {
  @override
  void initState() {
    super.initState();
    _cekRiwayatDanArahkan();
  }

  Future<void> _cekRiwayatDanArahkan() async {
    try {
      final items = await widget.service.fetchPengaduan();
      if (!mounted) return;

      final Widget tujuan = items.isEmpty
          ? FormPengaduanPage(service: widget.service)
          : RiwayatPengaduanPage(service: widget.service);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => tujuan),
      );
    } catch (_) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RiwayatPengaduanPage(service: widget.service),
        ),
      );
    }
  }

  Widget _buildSkeletonCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.55),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 140, height: 15),
              SkeletonBox(width: 72, height: 22, borderRadius: 20),
            ],
          ),
          SizedBox(height: 10),
          SkeletonBox(width: 100, height: 11),
          SizedBox(height: 12),
          SkeletonBox(width: double.infinity, height: 13),
          SizedBox(height: 6),
          SkeletonBox(width: 220, height: 13),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(title: 'Pengaduan Warga'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Skeleton Header / Ringkasan
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.55),
                  ),
                ),
                child: const Row(
                  children: [
                    SkeletonBox(width: 44, height: 44, borderRadius: 12),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 160, height: 15),
                          SizedBox(height: 8),
                          SkeletonBox(width: double.infinity, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Skeleton Daftar Kartu Pengaduan
              Expanded(
                child: ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 4,
                  itemBuilder: (_, __) => _buildSkeletonCard(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}