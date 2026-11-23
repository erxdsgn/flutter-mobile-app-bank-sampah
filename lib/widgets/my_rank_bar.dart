import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../core/app_colors.dart';
import '../../models/leaderboard_model.dart';

/// Kartu "Posisi kamu" yang menempel di bagian bawah halaman.
class MyRankBar extends StatelessWidget {
  final List<LeaderboardEntry> entries;

  const MyRankBar({super.key, required this.entries});

  String _resolveInitials(LeaderboardEntry entry) {
    if (entry.initials.trim().isNotEmpty) {
      return entry.initials.trim().toUpperCase();
    }
    final parts = entry.nama.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    // Mencari posisi pengguna yang sedang login di dalam list leaderboard
    final index = entries.indexWhere((e) => e.isCurrentUser);
    if (index == -1) return const SizedBox.shrink();

    final me = entries[index];
    final rank = index + 1;
    final isTopOne = rank == 1;

    String hint;
    if (isTopOne) {
      hint = 'Kamu di puncak! Pertahankan poinmu.';
    } else {
      final gap = entries[index - 1].totalPoints - me.totalPoints;
      if (gap <= 0) {
        hint = 'Poin sama! Setor lagi untuk menyusul peringkat ${rank - 1}';
      } else {
        final needed =
            gap + 1; // Minimal butuh 1 poin lebih banyak untuk naik rank
        hint = 'Setor lagi untuk tambah $needed poin ke peringkat ${rank - 1}';
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Avatar inisial dengan kontras yang jelas
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isTopOne
                        ? const Color(0xFFFBBF24)
                        : AppColors.primary.withOpacity(0.3),
                    width: isTopOne ? 2 : 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  _resolveInitials(me),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Peringkat kamu #$rank',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isTopOne
                                ? AppColors.warningBg
                                : AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${me.totalPoints} P',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isTopOne
                                  ? AppColors.warningText
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          isTopOne
                              ? FluentIcons.trophy_16_filled
                              : FluentIcons.arrow_trending_16_regular,
                          size: 14,
                          color: isTopOne
                              ? AppColors.warningText
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            hint,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.subtitle,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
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
}