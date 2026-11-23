// lib/views/home/home_page.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../core/helpers/transaction_helpers.dart';
import '../../models/artikel_model.dart';
import '../../models/transaksi_model.dart';
import '../../services/api_service.dart';
import '../../services/artikel_service.dart';
import '../../services/setoran_service.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/reminder_banner.dart';
import '../../widgets/section_header.dart';
import '../../widgets/skeleton_box.dart';
import '../../widgets/transaction_history_card.dart';
import '../../widgets/transaction_tile.dart';
import '../history/history_detail_page.dart';
import '../news/artikel_event_page.dart';
import '../price/price_page.dart';
import '../product/product_page.dart';
import '../setoran/setor_sampah_page.dart';
import 'help_center_page.dart';
import 'jadwal_setoran_page.dart';
import 'leaderboard_page.dart';

class HomePage extends StatefulWidget {
  final String userName;
  final VoidCallback? onOpenProduk;
  final VoidCallback? onOpenRiwayat;
  final VoidCallback? onOpenProfile;

  const HomePage({
    super.key,
    this.userName = 'NASABAH',
    this.onOpenProduk,
    this.onOpenRiwayat,
    this.onOpenProfile,
  });

  @override
  State<HomePage> createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  bool _hideBalance = false;
  final ScrollController _scrollController = ScrollController();

  static const double _headerHeight = 62;
  static const double _scrollThreshold = 80;
  static const double _greenOverlap = 180;

  double _balance = 0.0;
  String _accountNumber = '';
  String _bankEwallet = '';
  String _accountOwner = '';
  String _accountStatus = 'unverified';

  final ArtikelService _artikelService = ArtikelService();
  List<ItemDataModel> _homeArtikelList = [];
  bool _loadingArtikel = true;

  final SetoranService _setoranService = SetoranService();
  List<TransaksiModel> _transactions = [];
  bool _loadingRiwayat = true;
  String? _riwayatError;

  static const int _maxHomeTransactions = 5;

  @override
  void initState() {
    super.initState();
    _loadBalance();
    _loadRiwayat();
    _loadHomeArtikel();
  }

  /// Method publik untuk memuat ulang seluruh data beranda dari luar widget
  void reload() {
    _loadBalance();
    _loadRiwayat();
    _loadHomeArtikel();
  }

  Future<void> _loadHomeArtikel() async {
    try {
      final result = await _artikelService.fetchArtikel();
      if (!mounted) return;
      setState(() {
        _homeArtikelList = result;
        _loadingArtikel = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingArtikel = false;
      });
      debugPrint('Gagal memuat artikel beranda: $e');
    }
  }

  Future<void> _loadRiwayat() async {
    if (mounted) {
      setState(() {
        _loadingRiwayat = true;
        _riwayatError = null;
      });
    }

    List<TransaksiModel>? result;
    String? error;

    try {
      final prefs = await SharedPreferences.getInstance();
      const tokenKeys = [
        'token',
        'auth_token',
        'access_token',
        'token_warga',
        'bearer_token',
      ];
      String token = '';
      for (final key in tokenKeys) {
        final value = prefs.getString(key);
        if (value != null && value.isNotEmpty) {
          token = value;
          break;
        }
      }

      if (token.isEmpty) {
        throw Exception(
          'Token tidak ditemukan di penyimpanan. Coba login ulang.',
        );
      }

      result = await _setoranService.getHistory(token);
    } on TimeoutException {
      error = 'Server tidak merespons. Periksa koneksi lalu coba lagi.';
    } on SocketException catch (e) {
      error = 'Tidak dapat terhubung ke server. ($e)';
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }

    if (!mounted) return;
    setState(() {
      _loadingRiwayat = false;
      if (result != null) {
        _transactions = result.take(_maxHomeTransactions).toList();
      } else {
        _riwayatError = error ?? 'Gagal memuat riwayat.';
      }
    });
  }

  StatusSetoran _parseStatus(String statusStr) {
    final s = statusStr.toLowerCase();
    if (s.contains('terima') ||
        s.contains('selesai') ||
        s.contains('berhasil') ||
        s.contains('approved')) {
      return StatusSetoran.diterima;
    }
    if (s.contains('tolak') || s.contains('reject')) {
      return StatusSetoran.ditolak;
    }
    return StatusSetoran.menunggu;
  }

  String _transactionSubtitle(TransaksiModel trx) {
    final status = _parseStatus(trx.status);
    final nilai = formatRupiah(trx.totalNilai);

    switch (status) {
      case StatusSetoran.diterima:
        return 'Saldo+ $nilai';
      case StatusSetoran.menunggu:
        return 'Saldo+ $nilai';
      case StatusSetoran.ditolak:
        return 'Ditolak $nilai';
    }
  }

  List<ReminderItem> _buildReminderItems() {
    final List<ReminderItem> reminders = [
      ReminderItem(
        title: 'Waktunya setor sampah!',
        subtitle: 'Segera input data setoran Anda.',
        icon: FluentIcons.calendar_edit_24_filled,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const JadwalSetoranPage()),
          );
        },
      ),
    ];

    final hasPending = _transactions.any(
      (trx) => _parseStatus(trx.status) == StatusSetoran.menunggu,
    );
    if (hasPending) {
      reminders.add(
        ReminderItem(
          title: 'Setoran sedang diverifikasi',
          subtitle: 'Pantau status konfirmasi petugas.',
          icon: FluentIcons.timer_24_filled,
          onTap: widget.onOpenRiwayat ?? () => _comingSoon('Riwayat transaksi'),
        ),
      );
    }

    if (_accountNumber.isEmpty) {
      reminders.add(
        ReminderItem(
          title: 'Lengkapi rekening pencairan!',
          subtitle: 'Isi nomor rekening agar saldo bisa ditarik.',
          icon: FluentIcons.wallet_24_filled,
          onTap: widget.onOpenProfile ?? () => _comingSoon('Halaman profile'),
        ),
      );
    }

    final latestEvents =
        _homeArtikelList.where((item) => item.isEvent).toList();
    if (latestEvents.isNotEmpty) {
      final event = latestEvents.first;
      reminders.add(
        ReminderItem(
          title: event.title,
          subtitle: event.extraInfo ?? 'Lihat informasi acara terbaru.',
          icon: FluentIcons.megaphone_loud_24_filled,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => event.isExternalLink
                    ? WebViewArtikelPage(
                        title: event.title,
                        url: event.linkUrl!,
                      )
                    : DetailPage(data: event),
              ),
            );
          },
        ),
      );
    }

    if (reminders.length < 3) {
      reminders.add(
        ReminderItem(
          title: 'Cek harga sampah hari ini!',
          subtitle: 'Lihat daftar harga terbaru tiap kategori.',
          icon: FluentIcons.tag_24_filled,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PricePage()),
            );
          },
        ),
      );
    }

    return reminders.take(3).toList();
  }

  Widget _buildHomeTransactionSection() {
    if (_loadingRiwayat) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 130, height: 18, borderRadius: 4),
              SkeletonBox(width: 45, height: 14, borderRadius: 4),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(
            3,
            (index) => const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: SkeletonBox(
                width: double.infinity,
                height: 64,
                borderRadius: 14,
              ),
            ),
          ),
        ],
      );
    }

    if (_riwayatError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          children: [
            Text(
              _riwayatError!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF5D736B)),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loadRiwayat,
              child: Text(
                'Coba lagi',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_transactions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        child: Center(
          child: Text(
            'Belum ada transaksi.',
            style: TextStyle(fontSize: 13.5, color: Color(0xFF5D736B)),
          ),
        ),
      );
    }

    return TransactionHistoryCard(
      title: 'Riwayat Transaksi',
      actionText: 'semua',
      onSeeAll: widget.onOpenRiwayat ?? () => _comingSoon('Riwayat transaksi'),
      children: _transactions.map((trx) {
        return TransactionTile(
          title: 'Setor Sampah',
          subtitle: _transactionSubtitle(trx),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailHistoryPage(transaksi: trx),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  // ============================================================
  // _loadBalance(): Fetch saldo dari endpoint /me (SUDAH ADA di api.php)
  // ============================================================
  Future<void> _loadBalance() async {
    final prefs = await SharedPreferences.getInstance();

    // 1) Tampilkan cache lokal dulu agar UI cepat responsif.
    final cachedSaldo = prefs.getDouble('saldo_warga') ??
        prefs.getDouble('saldo') ??
        0.0;
    final cachedNoRek = prefs.getString('nomor_rekening') ?? '';
    final cachedBank = prefs.getString('nama_bank_ewallet') ?? '';
    final cachedOwner = prefs.getString('nama_pemilik_rekening') ?? '';
    final cachedStatus = prefs.getString('status_rekening') ?? 'unverified';

    if (mounted) {
      setState(() {
        _balance = cachedSaldo;
        _accountNumber = cachedNoRek;
        _bankEwallet = cachedBank;
        _accountOwner = cachedOwner;
        _accountStatus = cachedStatus;
      });
    }

    // 2) Fetch data terbaru dari API — pakai endpoint /me.
    try {
      final token = prefs.getString('auth_token') ??
          prefs.getString('token') ??
          '';
      if (token.isEmpty) {
        debugPrint('[ME] Token kosong, skip fetch API.');
        return;
      }

      final response = await ApiService.get('me');
      debugPrint('[ME] GET /me status: ${response.statusCode}');
      debugPrint('[ME] GET /me body: ${response.body}');

      if (response.statusCode != 200) {
        debugPrint('[ME] Fetch gagal, tetap pakai cache.');
        return;
      }

      // Parse struktur respons /me. Mendukung beberapa bentuk:
      // A) { data: { profil: { saldo, ... } } }
      // B) { data: { user: {...}, profil: {...} } }
      // C) { data: { warga: { saldo, ... } } }
      // D) { data: { saldo, ... } }
      // E) { profil: {...} } / { saldo, ... }  (tanpa data wrapper)
      final dynamic body = jsonDecode(response.body);
      final Map root = (body is Map) ? body : <String, dynamic>{};

      final Map data =
          (root['data'] is Map) ? root['data'] as Map : root;

      // Cari objek yang berisi saldo — coba beberapa lokasi umum.
      Map? profil;
      final candidates = <dynamic>[
        data['profil'],
        data['warga'],
        (data['user'] is Map) ? (data['user'] as Map)['profil'] : null,
        (data['user'] is Map) ? (data['user'] as Map)['warga'] : null,
        root['profil'],
        root['warga'],
      ];
      for (final c in candidates) {
        if (c is Map) {
          profil = c;
          break;
        }
      }
      // Fallback: kalau saldo langsung ada di `data` atau `root`.
      profil ??= (data.containsKey('saldo') || data.containsKey('balance'))
          ? data
          : (root.containsKey('saldo') || root.containsKey('balance'))
              ? root
              : <String, dynamic>{};

      final freshSaldo = _parseSaldo(
        profil['saldo'] ?? profil['balance'] ?? profil['wallet_saldo'] ?? 0,
      );
      final freshNoRek =
          profil['nomor_rekening']?.toString() ?? cachedNoRek;
      final freshBank =
          profil['nama_bank_ewallet']?.toString() ?? cachedBank;
      final freshOwner =
          profil['nama_pemilik_rekening']?.toString() ?? cachedOwner;
      final freshStatus =
          profil['status_rekening']?.toString() ?? cachedStatus;

      debugPrint('[ME] Saldo fresh: $freshSaldo');

      // 3) Simpan ke prefs — tulis dua key sekaligus biar konsisten.
      await prefs.setDouble('saldo_warga', freshSaldo);
      await prefs.setDouble('saldo', freshSaldo);
      await prefs.setString('nomor_rekening', freshNoRek);
      await prefs.setString('nama_bank_ewallet', freshBank);
      await prefs.setString('nama_pemilik_rekening', freshOwner);
      await prefs.setString('status_rekening', freshStatus);

      if (mounted) {
        setState(() {
          _balance = freshSaldo;
          _accountNumber = freshNoRek;
          _bankEwallet = freshBank;
          _accountOwner = freshOwner;
          _accountStatus = freshStatus;
        });
      }
    } catch (e) {
      debugPrint('[ME] Gagal fetch profil, pakai cache: $e');
    }
  }

  /// Parsing saldo yang aman dari num / string berformat Rp.
  double _parseSaldo(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      String s = value.trim().replaceAll('Rp', '').replaceAll(' ', '');
      if (s.isEmpty) return 0.0;
      if (s.contains('.') && s.contains(',')) {
        // 5.000,50 -> 5000.50
        s = s.replaceAll('.', '').replaceAll(',', '.');
      } else if (s.contains('.')) {
        // 5.000 -> 5000 (3 digit di belakang titik = ribuan)
        final parts = s.split('.');
        if (parts.last.length == 3) s = s.replaceAll('.', '');
      } else if (s.contains(',')) {
        s = s.replaceAll(',', '.');
      }
      return double.tryParse(s) ?? 0.0;
    }
    return 0.0;
  }
  // ============================================================

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  double get _progress {
    final offset =
        _scrollController.hasClients ? _scrollController.offset : 0.0;
    return (offset / _scrollThreshold).clamp(0.0, 1.0);
  }

  String _formatRupiah(double value) {
    final parts = value.toStringAsFixed(2).split('.');
    final integer = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'Rp$integer,${parts[1]}';
  }

  void _comingSoon(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature belum tersedia'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return AnimatedBuilder(
      animation: _scrollController,
      child: Scaffold(
        backgroundColor: AppColors.surfaceGrey,
        body: Stack(
          children: [
            RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                await Future.wait([
                  _loadBalance(),
                  _loadRiwayat(),
                  _loadHomeArtikel(),
                ]);
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: topPadding + _headerHeight + _greenOverlap,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.primary,
                                  Color.lerp(
                                    AppColors.primary,
                                    AppColors.primaryDark,
                                    0.35,
                                  )!,
                                ],
                              ),
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(36),
                              ),
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            SizedBox(height: topPadding + _headerHeight),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: _buildSummary(),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: SectionHeader(
                        title: 'Informasi & Tips:',
                        actionText: 'semua',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ArtikelEventPage(),
                            ),
                          ).then((_) => reload());
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 176,
                      child: _loadingArtikel
                          ? ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                              itemCount: 3,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 16),
                              itemBuilder: (context, index) {
                                return const SkeletonBox(
                                  width: 276,
                                  height: 152,
                                  borderRadius: 16,
                                );
                              },
                            )
                          : _homeArtikelList.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Belum ada informasi.',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: Color(0xFF5D736B),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    8,
                                    24,
                                    16,
                                  ),
                                  itemCount: _homeArtikelList.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 16),
                                  itemBuilder: (context, index) {
                                    final item = _homeArtikelList[index];

                                    return _HomeArtikelCard(
                                      width: 276,
                                      height: 152,
                                      data: item,
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                item.isExternalLink
                                                    ? WebViewArtikelPage(
                                                        title: item.title,
                                                        url: item.linkUrl!,
                                                      )
                                                    : DetailPage(data: item),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildHomeTransactionSection(),
                    ),
                    SizedBox(height: 24 + bottomPadding),
                  ],
                ),
              ),
            ),
            _buildFixedHeader(topPadding),
          ],
        ),
      ),
      builder: (context, child) {
        final double progress = _progress;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: progress > 0.5
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
          child: child!,
        );
      },
    );
  }

  Widget _buildFixedHeader(double topPadding) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _scrollController,
        builder: (context, child) {
          final double progress = _progress;
          final double colorProgress = Curves.easeOut.transform(
            (progress * 1.5).clamp(0.0, 1.0),
          );

          final Color textColor = Color.lerp(
            Colors.white,
            const Color(0xFF182B24),
            colorProgress,
          )!;
          final Color subTextColor = Color.lerp(
            Colors.white70,
            const Color(0xFF5D736B),
            colorProgress,
          )!;
          final Color iconBgColor = Color.lerp(
            Colors.white.withOpacity(0.22),
            AppColors.primary.withOpacity(0.12),
            colorProgress,
          )!;
          final Color iconColor = Color.lerp(
            Colors.white,
            AppColors.primaryDark,
            colorProgress,
          )!;

          return ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 14 * progress,
                sigmaY: 14 * progress,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.88 * progress),
                      Colors.white.withOpacity(0.70 * progress),
                    ],
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.black.withOpacity(0.06 * progress),
                    ),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    topPadding > 12 ? topPadding - 12 : 4,
                    24,
                    0,
                  ),
                  child: SizedBox(
                    height: _headerHeight,
                    child: _buildGreeting(
                      textColor,
                      subTextColor,
                      iconBgColor,
                      iconColor,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGreeting(
    Color textColor,
    Color subTextColor,
    Color iconBgColor,
    Color iconColor,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Halo,',
                style: TextStyle(fontSize: 13, color: subTextColor),
              ),
              Text(
                widget.userName.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
        _HeaderIconButton(
          icon: FluentIcons.trophy_24_regular,
          bgColor: iconBgColor,
          iconColor: iconColor,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LeaderboardPage()),
            );
          },
        ),
        const SizedBox(width: 8),
        _HeaderIconButton(
          icon: FluentIcons.headset_24_regular,
          bgColor: iconBgColor,
          iconColor: iconColor,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HelpCenterPage()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSummary() {
    final reminders = _buildReminderItems();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (reminders.isNotEmpty)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ReminderBanner(items: reminders),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: reminders.isNotEmpty ? 65 : 0),
          child: Transform.translate(
            offset: const Offset(0, -10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  BalanceCard(
                    balance: _formatRupiah(_balance),
                    accountNumber: _accountNumber.isEmpty
                        ? 'Belum tersedia'
                        : Formatters.rekening(_accountNumber),
                    isHidden: _hideBalance,
                    onToggleVisibility: () {
                      setState(() {
                        _hideBalance = !_hideBalance;
                      });
                    },
                    onAddAccount: widget.onOpenProfile ??
                        () {
                          _comingSoon('Halaman profile');
                        },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _QuickMenuItem(
                          svgPath: 'assets/images/recycle.svg',
                          label: 'Setor\nSampah',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SetorSampahPage(),
                              ),
                            ).then((_) {
                              reload();
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: _QuickMenuItem(
                          svgPath: 'assets/images/shopping-bag.svg',
                          label: 'Produk\nDaur Ulang',
                          onTap: widget.onOpenProduk ??
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductPage(
                                      tokenWarga: 'MASUKKAN_TOKEN_WARGA_ANDA',
                                    ),
                                  ),
                                );
                              },
                        ),
                      ),
                      Expanded(
                        child: _QuickMenuItem(
                          svgPath: 'assets/images/tag.svg',
                          label: 'Harga\nSampah',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const PricePage(),
                              ),
                            );
                          },
                        ),
                      ),
                      Expanded(
                        child: _QuickMenuItem(
                          svgPath: 'assets/images/calendar.svg',
                          label: 'Jadwal\nSetoran',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const JadwalSetoranPage(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeArtikelCard extends StatelessWidget {
  final double width;
  final double height;
  final ItemDataModel data;
  final VoidCallback onTap;

  const _HomeArtikelCard({
    required this.width,
    required this.height,
    required this.data,
    required this.onTap,
  });

  String _stripHtml(String htmlText) {
    return htmlText
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _readTimeLabel(String htmlText) {
    if (data.isExternalLink) return 'Sumber Web';
    final clean = _stripHtml(htmlText);
    if (clean.isEmpty) return '1 mnt baca';
    final words = clean.split(' ').where((w) => w.isNotEmpty).length;
    final minutes = (words / 180).ceil().clamp(1, 30);
    return '$minutes mnt baca';
  }

  String get _tema {
    return (data.bannerTema ??
            (data.isEvent
                ? 'event'
                : (data.category == 'Artikel' ? 'artikel' : 'edukasi')))
        .toLowerCase();
  }

  Color get _accentDark {
    if (_tema == 'event') return const Color(0xFF8A541E);
    if (_tema == 'artikel') return const Color(0xFF1E5C6B);
    return const Color(0xFF157A4E);
  }

  Color get _accentMain {
    if (_tema == 'event') return const Color(0xFFB07232);
    if (_tema == 'artikel') return const Color(0xFF2D7D8F);
    return const Color(0xFF1E9E66);
  }

  Color get _softBadgeBg {
    if (_tema == 'event') return const Color(0xFFFAEFDC);
    if (_tema == 'artikel') return const Color(0xFFE3F1F4);
    return const Color(0xFFE6F4ED);
  }

  Color get _softCardBg {
    if (_tema == 'event') return const Color(0xFFFDF9F3);
    if (_tema == 'artikel') return const Color(0xFFF4F9FA);
    return const Color(0xFFF6FBF8);
  }

  Color get _softBorderColor {
    if (_tema == 'event') return const Color(0xFFEBDEC8);
    if (_tema == 'artikel') return const Color(0xFFD2E4E8);
    return const Color(0xFFD5E8DE);
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImage =
        data.tipeTampilan == 'gambar' &&
        data.imageUrl != null &&
        data.imageUrl!.isNotEmpty;
    final bool isBanner = data.tipeTampilan == 'banner';

    if (isBanner) return _buildBannerCard();
    if (hasImage) return _buildImageCard();
    return _buildTextOnlyCard();
  }

  Widget _buildBadge({bool onDarkSurface = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: onDarkSurface ? Colors.white.withOpacity(0.92) : _softBadgeBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        data.category,
        style: TextStyle(
          color: _accentDark,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildImageCard() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _accentDark,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF182B24).withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  ApiService.fixImageUrl(data.imageUrl!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_accentDark, _accentMain],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.08),
                        Colors.black.withOpacity(0.35),
                        Colors.black.withOpacity(0.84),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _buildBadge(onDarkSurface: true),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.38),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _readTimeLabel(data.description),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        data.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          height: 1.28,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            'Baca selengkapnya',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.92),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            FluentIcons.arrow_right_16_regular,
                            size: 14,
                            color: Colors.white.withOpacity(0.92),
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
      ),
    );
  }

  Widget _buildBannerCard() {
    String pillLabel = 'EDUKASI SAMPAH';
    IconData watermarkIcon = FluentIcons.leaf_two_24_regular;

    if (_tema == 'event') {
      pillLabel = 'EVENT & AGENDA';
      watermarkIcon = FluentIcons.calendar_ltr_24_regular;
    } else if (_tema == 'artikel') {
      pillLabel = 'ARTIKEL PILIHAN';
      watermarkIcon = FluentIcons.document_text_24_regular;
    }

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_accentDark, _accentMain],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _accentDark.withOpacity(0.18),
            blurRadius: 12,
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
          child: Stack(
            children: [
              Positioned(
                right: -8,
                bottom: -10,
                child: Icon(
                  watermarkIcon,
                  size: 74,
                  color: Colors.white.withOpacity(0.14),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            pillLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _readTimeLabel(data.description),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        height: 1.28,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          'Baca selengkapnya',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.94),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          FluentIcons.arrow_right_16_regular,
                          size: 14,
                          color: Colors.white.withOpacity(0.94),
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

  Widget _buildTextOnlyCard() {
    final String cleanDesc = data.isExternalLink
        ? 'Ketuk untuk membaca artikel web secara lengkap.'
        : _stripHtml(data.description);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _softCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _softBorderColor),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF182B24).withOpacity(0.04),
            blurRadius: 10,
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
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildBadge(onDarkSurface: false),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        data.extraInfo ?? _readTimeLabel(data.description),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF7B8F88),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  data.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF182B24),
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  cleanDesc,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF5D736B),
                    height: 1.3,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Text(
                      'Baca selengkapnya',
                      style: TextStyle(
                        color: _accentDark,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      FluentIcons.arrow_right_16_regular,
                      size: 14,
                      color: _accentDark,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickMenuItem extends StatelessWidget {
  final String svgPath;
  final String label;
  final VoidCallback onTap;

  const _QuickMenuItem({
    required this.svgPath,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: SvgPicture.asset(svgPath, fit: BoxFit.contain),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF182B24),
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
        child: Icon(icon, size: 22, color: iconColor),
      ),
    );
  }
}