import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/artikel_model.dart';
import '../../services/api_service.dart';
import '../../services/artikel_service.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/search_input.dart';
import '../../widgets/skeleton_box.dart';
import 'detail_artikel_page.dart';
import 'webview_artikel_page.dart';

export 'detail_artikel_page.dart';
export 'webview_artikel_page.dart';

class ArtikelEventPage extends StatefulWidget {
  const ArtikelEventPage({super.key});

  @override
  State<ArtikelEventPage> createState() => _ArtikelEventPageState();
}

class _ArtikelEventPageState extends State<ArtikelEventPage> {
  String selectedFilter = 'All';
  final TextEditingController _searchController = TextEditingController();
  late Future<List<ItemDataModel>> _futureArtikel;
  final ArtikelService _artikelService = ArtikelService();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(() {
      final nextQuery = _searchController.text.trim().toLowerCase();
      if (_searchQuery != nextQuery) {
        setState(() {
          _searchQuery = nextQuery;
        });
      }
    });
  }

  void _loadData() {
    setState(() {
      _futureArtikel = _artikelService.fetchArtikel(
        jenis: selectedFilter == 'All' ? null : selectedFilter,
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _stripHtml(String htmlText) {
    return htmlText
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _estimateReadTime(String htmlText) {
    final clean = _stripHtml(htmlText);
    if (clean.isEmpty) return '1 mnt baca';
    final words = clean.split(' ').where((w) => w.isNotEmpty).length;
    final minutes = (words / 180).ceil().clamp(1, 30);
    return '$minutes mnt baca';
  }

  Color _chipColor(String filter) {
    if (filter == 'Event') return const Color(0xFF9C6024);
    if (filter == 'Artikel') return const Color(0xFF236B7C);
    return AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: PrimaryAppBar(
        title: 'Artikel & Event',
        actions: [
          IconButton(
            icon: const Icon(
              FluentIcons.arrow_sync_24_regular,
              color: Colors.white,
            ),
            onPressed: _loadData,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => _loadData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBarSection(),
                _buildFilterChips(),
                const SizedBox(height: 10),
                _buildTodayEventBanner(),
                const SizedBox(height: 16),
                _buildFutureListContent(),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBarSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: SearchInput(
        controller: _searchController,
        hintText: 'Cari artikel, edukasi, atau event...',
        onChanged: (value) {
          setState(() {
            _searchQuery = value.trim().toLowerCase();
          });
        },
      ),
    );
  }

  Widget _buildFilterChips() {
    const List<String> filters = ['All', 'Event', 'Edukasi', 'Artikel'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: filters.map((filter) {
            final bool isSelected = selectedFilter == filter;
            final String label = filter == 'All' ? 'Semua' : filter;
            final Color activeColor = _chipColor(filter);

            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    if (selectedFilter == filter) return;
                    setState(() {
                      selectedFilter = filter;
                    });
                    _loadData();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8.5,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? activeColor : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? activeColor : AppColors.border,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        color: isSelected ? Colors.white : AppColors.subtitle,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTodayEventBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi Bank Sampah',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Sahabat Ibu - Perumahan Gading',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kelola sampah rumah tangga jadi lebih mudah & produktif.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              FluentIcons.leaf_two_24_filled,
              color: Colors.white,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFutureListContent() {
    return FutureBuilder<List<ItemDataModel>>(
      future: _futureArtikel,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: List.generate(
                3,
                (index) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.border.withOpacity(0.7),
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(
                        width: double.infinity,
                        height: 156,
                        borderRadius: 12,
                      ),
                      SizedBox(height: 14),
                      Row(
                        children: [
                          SkeletonBox(width: 80, height: 22, borderRadius: 6),
                          SizedBox(width: 8),
                          SkeletonBox(width: 110, height: 14),
                        ],
                      ),
                      SizedBox(height: 10),
                      SkeletonBox(width: double.infinity, height: 18),
                      SizedBox(height: 6),
                      SkeletonBox(width: 220, height: 14),
                    ],
                  ),
                ),
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(32.0),
            child: Center(
              child: Column(
                children: [
                  const Icon(
                    FluentIcons.wifi_off_24_regular,
                    size: 36,
                    color: AppColors.hint,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Gagal memuat data. Pastikan koneksi internet aktif.\n(${snapshot.error})',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.subtitle,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(40.0),
            child: Center(
              child: Text(
                selectedFilter == 'All'
                    ? 'Belum ada konten atau event yang dipublikasikan.'
                    : 'Belum ada konten pada kategori $selectedFilter.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.subtitle,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }

        final List<ItemDataModel> dataList = snapshot.data!.where((item) {
          bool matchesCategory = true;
          if (selectedFilter == 'Event') {
            matchesCategory = item.isEvent;
          } else if (selectedFilter != 'All') {
            matchesCategory =
                item.category.toLowerCase() == selectedFilter.toLowerCase();
          }

          if (!matchesCategory) return false;

          if (_searchQuery.isEmpty) return true;
          final cleanDesc = _stripHtml(item.description).toLowerCase();
          return item.title.toLowerCase().contains(_searchQuery) ||
              (!item.isExternalLink && cleanDesc.contains(_searchQuery));
        }).toList();

        if (dataList.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(40.0),
            child: Center(
              child: Text(
                _searchQuery.isNotEmpty
                    ? 'Pencarian "${_searchController.text}" tidak ditemukan.'
                    : 'Belum ada konten pada kategori $selectedFilter.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.subtitle,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: dataList.map((item) => _buildItemCard(item)).toList(),
          ),
        );
      },
    );
  }

  Widget _buildItemCard(ItemDataModel data) {
    final palette = ArtikelCategoryPalette.of(data);
    final bool isExternal = data.isExternalLink;
    final String cleanDescription = isExternal
        ? 'Artikel dari sumber web — ketuk untuk membaca halaman asli secara lengkap.'
        : _stripHtml(data.description);
    final String readTime =
        isExternal ? 'Sumber Web' : _estimateReadTime(data.description);
    final bool hasImage =
        data.tipeTampilan == 'gambar' &&
        data.imageUrl != null &&
        data.imageUrl!.isNotEmpty;
    final bool isBanner = data.tipeTampilan == 'banner';
    final bool isTextOnly = !hasImage && !isBanner;

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: isTextOnly ? palette.softCardBg : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isTextOnly
              ? palette.softBorder
              : AppColors.border.withOpacity(0.75),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => isExternal
                    ? WebViewArtikelPage(
                        title: data.title,
                        url: data.linkUrl!,
                      )
                    : DetailPage(data: data),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasImage)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(17),
                  ),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Container(
                      width: double.infinity,
                      color: palette.badgeBg,
                      child: Image.network(
                        ApiService.fixImageUrl(data.imageUrl!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: palette.badgeBg,
                            alignment: Alignment.center,
                            child: Icon(
                              FluentIcons.image_24_regular,
                              color: palette.dark,
                              size: 32,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

              if (isBanner)
                ArtikelBannerHeader(data: data, isDetailPage: false),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildCategoryBadge(data, palette),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            data.extraInfo != null &&
                                    data.extraInfo!.isNotEmpty
                                ? '${data.extraInfo!} • $readTime'
                                : readTime,
                            style: const TextStyle(
                              color: AppColors.hint,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      data.title,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                        height: 1.32,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      cleanDescription,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.subtitle,
                        height: 1.5,
                      ),
                      maxLines: isTextOnly ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          'Baca selengkapnya',
                          style: TextStyle(
                            color: palette.dark,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          FluentIcons.arrow_right_16_regular,
                          color: palette.dark,
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(
    ItemDataModel data,
    ArtikelCategoryPalette palette,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: palette.badgeBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        data.category,
        style: TextStyle(
          color: palette.dark,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}