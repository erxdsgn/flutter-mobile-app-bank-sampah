import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../models/leaderboard_model.dart';

class LeaderboardTile extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;

  const LeaderboardTile({
    super.key,
    required this.rank,
    required this.entry,
  });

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
    final isMe = entry.isCurrentUser;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      color: isMe ? AppColors.surfaceTint : Colors.transparent,
      child: Row(
        children: [
          // 1. Nomor Peringkat
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isMe ? AppColors.primary : AppColors.subtitle,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // 2. Avatar Lingkaran dengan Inisial
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
              border: Border.all(
                color: isMe
                    ? AppColors.primary.withOpacity(0.4)
                    : AppColors.avatarBorder,
                width: isMe ? 1.5 : 1,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              _resolveInitials(entry),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // 3. Nama Warga Ringkas & Subteks Frekuensi Setor
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        Formatters.formatNamaRingkas(
                          entry.nama,
                          maxCharLimit: 18,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.text,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Kamu',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (entry.totalSetor > 0) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        FluentIcons.leaf_two_16_regular,
                        size: 13,
                        color: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${entry.totalSetor}x setor',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.subtitle,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),

          // 4. Badge Total Poin di Sebelah Kanan
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${entry.totalPoints} P',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}