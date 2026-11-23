import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import '../../core/app_colors.dart';
import '../../models/leaderboard_model.dart';
import '../../services/leaderboard_service.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/skeleton_box.dart';
import '../../widgets/leaderboard_tile.dart';
import '../../widgets/my_rank_bar.dart';
import '../../widgets/podium.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  final LeaderboardService _leaderboardService = LeaderboardService();
  late Future<List<LeaderboardEntry>> _future;

  @override
  void initState() {
    super.initState();
    _future = _leaderboardService.fetchSeasonIni();
  }

  void _refresh() {
    setState(() {
      _future = _leaderboardService.fetchSeasonIni();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(title: "Papan Peringkat"),
      body: SafeArea(
        top: false,
        child: FutureBuilder<List<LeaderboardEntry>>(
          future: _future,
          builder: (context, snapshot) {
            final entries = snapshot.data;

            return Column(
              children: [
                Expanded(
                  child: _buildBody(snapshot, entries),
                ),
                if (entries != null && entries.isNotEmpty)
                  MyRankBar(entries: entries),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    AsyncSnapshot<List<LeaderboardEntry>> snapshot,
    List<LeaderboardEntry>? entries,
  ) {
    if (snapshot.connectionState != ConnectionState.done) {
      return ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 280,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: const SkeletonBox(
              width: double.infinity,
              height: 230,
              borderRadius: 24,
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                SkeletonBox(width: double.infinity, height: 64, borderRadius: 14),
                SizedBox(height: 10),
                SkeletonBox(width: double.infinity, height: 64, borderRadius: 14),
                SizedBox(height: 10),
                SkeletonBox(width: double.infinity, height: 64, borderRadius: 14),
              ],
            ),
          ),
        ],
      );
    }

    if (snapshot.hasError || entries == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              FluentIcons.cloud_dismiss_24_regular,
              size: 40,
              color: AppColors.hint,
            ),
            const SizedBox(height: 10),
            const Text(
              'Gagal memuat papan peringkat',
              style: TextStyle(color: AppColors.subtitle),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _refresh,
              icon: const Icon(
                FluentIcons.arrow_sync_20_regular,
                color: AppColors.primary,
                size: 18,
              ),
              label: const Text(
                'Coba lagi',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (entries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              FluentIcons.trophy_24_regular,
              size: 40,
              color: AppColors.hint,
            ),
            SizedBox(height: 10),
            Text(
              'Belum ada data setoran di periode ini',
              style: TextStyle(color: AppColors.subtitle),
            ),
          ],
        ),
      );
    }

    final showPodium = entries.length >= 3;
    final rest = showPodium ? entries.skip(3).toList() : entries;
    final startRank = showPodium ? 4 : 1;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          // Header + Podium 3 Besar menyatu dengan AppColors.primary
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primary,
                  AppColors.primaryDark,
                ],
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        FluentIcons.leaf_two_20_filled,
                        size: 14,
                        color: AppColors.primarySoft,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Setor terbanyak',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.95),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (showPodium)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Podium(
                      first: entries[0],
                      second: entries[1],
                      third: entries[2],
                    ),
                  )
                else
                  const SizedBox(height: 16),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // List Peringkat 4 ke bawah
          if (rest.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: rest.length,
                separatorBuilder: (context, index) => const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: AppColors.divider,
                ),
                itemBuilder: (context, index) {
                  return LeaderboardTile(
                    rank: startRank + index,
                    entry: rest[index],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}