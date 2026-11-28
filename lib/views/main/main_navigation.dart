// lib/views/main/main_navigation.dart
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../history/history_page.dart';
import '../home/home_page.dart';
import '../product/product_page.dart';
import '../profile/profile_page.dart';

class MainNavigation extends StatefulWidget {
  final String userName;
  final String tokenWarga;

  const MainNavigation({
    super.key,
    this.userName = 'NASABAH',
    required this.tokenWarga,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  static const int _tabBeranda = 0;
  static const int _tabProduk = 1;
  static const int _tabRiwayat = 2;
  static const int _tabProfile = 3;

  int _currentIndex = _tabBeranda;

  // Key untuk memicu reload pada HomePage & HistoryPage secara terpisah
  final GlobalKey<HomePageState> _homeKey = GlobalKey<HomePageState>();
  final GlobalKey<HistoryPageState> _historyKey = GlobalKey<HistoryPageState>();

  late final List<Widget> _pages;

  static const _items = [
    NavItemData(
      activeIcon: FluentIcons.home_24_filled,
      inactiveIcon: FluentIcons.home_24_regular,
      label: 'Beranda',
    ),
    NavItemData(
      activeIcon: FluentIcons.cart_24_filled,
      inactiveIcon: FluentIcons.cart_24_regular,
      label: 'Produk',
    ),
    NavItemData(
      activeIcon: FluentIcons.document_text_24_filled,
      inactiveIcon: FluentIcons.document_text_24_regular,
      label: 'Riwayat',
    ),
    NavItemData(
      activeIcon: FluentIcons.person_24_filled,
      inactiveIcon: FluentIcons.person_24_regular,
      label: 'Profil',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(
        key: _homeKey,
        userName: widget.userName,
        onOpenProduk: () => _goToTab(_tabProduk),
        onOpenRiwayat: () => _goToTab(_tabRiwayat),
        onOpenProfile: () => _goToTab(_tabProfile),
      ),
      ProductPage(
        tokenWarga: widget.tokenWarga,
        onBackToHome: () => _goToTab(_tabBeranda),
      ),
      HistoryPage(
        key: _historyKey,
        token: widget.tokenWarga,
        onBackToHome: () => _goToTab(_tabBeranda),
      ),
      ProfilePage(
        onBackToHome: () => _goToTab(_tabBeranda),
      ),
    ];
  }

  void _goToTab(int index) {
    final pindahKeBeranda = index == _tabBeranda && _currentIndex != _tabBeranda;
    final pindahKeRiwayat = index == _tabRiwayat && _currentIndex != _tabRiwayat;

    setState(() => _currentIndex = index);

    // Otomatis refresh data saat pengguna berpindah kembali ke tab Beranda
    if (pindahKeBeranda) {
      _homeKey.currentState?.reload();
    }

    // Otomatis refresh data saat pengguna berpindah ke tab Riwayat
    if (pindahKeRiwayat) {
      _historyKey.currentState?.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAtBeranda = _currentIndex == _tabBeranda;

    return PopScope(
      canPop: isAtBeranda,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !isAtBeranda) {
          _goToTab(_tabBeranda);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceGrey,
        body: IndexedStack(index: _currentIndex, children: _pages),
        bottomNavigationBar: BottomNavBar(
          items: _items,
          currentIndex: _currentIndex,
          onTap: _goToTab,
        ),
      ),
    );
  }
}