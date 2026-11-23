import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../core/app_colors.dart';
import '../core/formatters.dart'; // Sesuaikan path jika file Formatters berada di folder lain
import '../models/leaderboard_model.dart';

class Podium extends StatelessWidget {
  final LeaderboardEntry first;
  final LeaderboardEntry second;
  final LeaderboardEntry third;

  const Podium({
    super.key,
    required this.first,
    required this.second,
    required this.third,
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _buildPodiumItem(
            entry: second,
            rank: 2,
            pedestalHeight: 76,
            avatarSize: 54,
            accentColor: AppColors.neutralLight, // Perak
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildPodiumItem(
            entry: first,
            rank: 1,
            pedestalHeight: 104,
            avatarSize: 66,
            accentColor: const Color(0xFFFBBF24), // Emas
            isFirst: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildPodiumItem(
            entry: third,
            rank: 3,
            pedestalHeight: 62,
            avatarSize: 52,
            accentColor: const Color(0xFFE5A972), // Perunggu
          ),
        ),
      ],
    );
  }

  Widget _buildPodiumItem({
    required LeaderboardEntry entry,
    required int rank,
    required double pedestalHeight,
    required double avatarSize,
    required Color accentColor,
    bool isFirst = false,
  }) {
    final String displayName = Formatters.formatNamaRingkas(
      entry.nama,
      maxCharLimit: isFirst ? 16 : 14,
    );
    final int displayPoints = entry.totalPoints;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isFirst) ...[
          Icon(
            FluentIcons.trophy_24_filled,
            color: accentColor,
            size: 24,
          ),
          const SizedBox(height: 4),
        ],
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primarySoft,
            border: Border.all(
              color: accentColor,
              width: isFirst ? 3 : 2.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withOpacity(0.28),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            _resolveInitials(entry),
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: isFirst ? 19 : 15,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isFirst ? FontWeight.bold : FontWeight.w600,
            fontSize: isFirst ? 13 : 12,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$displayPoints P',
            style: TextStyle(
              color: isFirst ? AppColors.warningBg : AppColors.primarySoft,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          height: pedestalHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(isFirst ? 0.22 : 0.14),
                Colors.white.withOpacity(0.05),
              ],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            border: Border(
              top: BorderSide(
                color: accentColor.withOpacity(0.8),
                width: 2,
              ),
              left: BorderSide(color: Colors.white.withOpacity(0.15)),
              right: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
          ),
          alignment: Alignment.center,
          child: Container(
            width: isFirst ? 34 : 28,
            height: isFirst ? 34 : 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withOpacity(0.22),
              border: Border.all(color: accentColor, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
              '$rank',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: isFirst ? 16 : 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}