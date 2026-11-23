// lib/widgets/reminder_banner.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../core/app_colors.dart';

class ReminderItem {
  final String title;
  final String subtitle;
  final String actionText;
  final IconData icon;
  final VoidCallback? onTap;

  const ReminderItem({
    required this.title,
    required this.subtitle,
    this.actionText = 'Klik disini',
    this.icon = FluentIcons.calendar_edit_24_filled, // Default icon Fluent
    this.onTap,
  });
}

/// Banner pengingat hijau muda dengan auto-scroll vertikal (maksimal 3 slide).
/// Indikator titik di kiri otomatis mengikuti slide yang sedang terbuka.
class ReminderBanner extends StatefulWidget {
  final List<ReminderItem> items;
  final double topInset;
  final Duration autoScrollDuration;

  const ReminderBanner({
    super.key,
    required this.items,
    this.topInset = 28,
    this.autoScrollDuration = const Duration(seconds: 4),
  });

  @override
  State<ReminderBanner> createState() => _ReminderBannerState();
}

class _ReminderBannerState extends State<ReminderBanner> {
  late final PageController _pageController;
  Timer? _timer;
  int _currentIndex = 0;

  // Batasi maksimal 3 slide
  List<ReminderItem> get _visibleItems => widget.items.take(3).toList();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
    });
  }

  @override
  void didUpdateWidget(covariant ReminderBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _currentIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
      _startAutoScroll();
    } else if (_visibleItems.length > 1 && (_timer == null || !_timer!.isActive)) {
      _startAutoScroll();
    }
  }

  void _startAutoScroll() {
    _timer?.cancel();
    if (_visibleItems.length <= 1) return;

    _timer = Timer.periodic(widget.autoScrollDuration, (_) {
      if (!mounted || !_pageController.hasClients) return;

      // Jika sudah sampai slide terakhir, otomatis kembali ke slide awal (index 0)
      final nextIndex = (_currentIndex + 1) % _visibleItems.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _visibleItems;
    if (items.isEmpty) return const SizedBox.shrink();

    return MediaQuery.withClampedTextScaling(
      minScaleFactor: 1.0,
      maxScaleFactor: 1.08,
      child: Container(
        height: 74 + widget.topInset,
        padding: EdgeInsets.fromLTRB(10, widget.topInset, 10, 4),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Indikator titik vertikal di kiri (menunjukkan slide ke berapa yang terbuka)
            if (items.length > 1) ...[
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(items.length, (i) {
                  final active = i == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    width: 5,
                    height: active ? 14 : 5,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.hint,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
              const SizedBox(width: 8),
            ],

            // Konten slide bergerak ke atas
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: items.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                  _startAutoScroll();
                },
                itemBuilder: (context, index) {
                  final item = items[index];
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: item.onTap,
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            item.icon,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.text,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              item.actionText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary.withOpacity(0.8),
                              ),
                            ),
                            const Icon(
                              FluentIcons.chevron_right_24_regular, // Menggunakan chevron dari Fluent Icons
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}