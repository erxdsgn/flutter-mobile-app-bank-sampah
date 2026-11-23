import 'package:device_calendar/device_calendar.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/app_colors.dart';
import '../../models/jadwal_setoran_model.dart';
import '../../services/jadwal_setoran_service.dart';
import '../../widgets/primary_app_bar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/skeleton_box.dart';

class JadwalSetoranPage extends StatefulWidget {
  const JadwalSetoranPage({super.key});

  @override
  State<JadwalSetoranPage> createState() => _JadwalSetoranPageState();
}

class _JadwalSetoranPageState extends State<JadwalSetoranPage> {
  final JadwalSetoranService _service = JadwalSetoranService();
  final DeviceCalendarPlugin _calendarPlugin = DeviceCalendarPlugin();

  bool _isLoading = true;
  bool _isSavingReminder = false;
  String? _selectedSessionId;

  // Menyimpan ID sesi yang sudah diaktifkan pengingatnya secara independen
  final Set<String> _activeReminderSessionIds = {};

  List<JadwalSetoran> _monthlySessions = [];

  @override
  void initState() {
    super.initState();
    tz_data.initializeTimeZones();
    _fetchScheduleData();
  }

  /// Mengambil data dari Backend Laravel & mengurutkan:
  /// - Sesi aktif: diurutkan dari tanggal paling dekat ke mendatang
  /// - Sesi selesai: dipindahkan ke paling bawah sebagai riwayat
  Future<void> _fetchScheduleData() async {
    try {
      final data = await _service.getJadwalSetoran();
      if (mounted) {
        final activeSessions = data.where((s) => !s.isCompleted).toList();
        final completedSessions = data.where((s) => s.isCompleted).toList();

        activeSessions.sort((a, b) => a.fullDate.compareTo(b.fullDate));
        completedSessions.sort((a, b) => b.fullDate.compareTo(a.fullDate));

        final sortedData = [...activeSessions, ...completedSessions];

        setState(() {
          _monthlySessions = sortedData;
          _isLoading = false;
          _selectedSessionId =
              activeSessions.isNotEmpty ? activeSessions.first.id : null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  /// Hanya mengembalikan sesi yang BELUM selesai (aktif / mendatang).
  /// Jika semua jadwal sudah terlewat, bernilai null.
  JadwalSetoran? get _activeSession {
    final activeList = _monthlySessions.where((s) => !s.isCompleted).toList();
    if (activeList.isEmpty) return null;
    return activeList.firstWhere(
      (s) => s.id == _selectedSessionId,
      orElse: () => activeList.first,
    );
  }

  /// Menyimpan agenda 1-Klik secara langsung ke dalam Kalender HP (Background)
  Future<void> _addToDeviceCalendarDirectly(JadwalSetoran session) async {
    final isReminderActive = _activeReminderSessionIds.contains(session.id);

    // Toggle matikan pengingat
    if (isReminderActive) {
      setState(() {
        _activeReminderSessionIds.remove(session.id);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengingat setoran dibatalkan.'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    setState(() => _isSavingReminder = true);

    try {
      // 1. Minta & validasi izin akses Kalender Perangkat
      var permissionsGranted = await _calendarPlugin.hasPermissions();
      if (!permissionsGranted.isSuccess || !(permissionsGranted.data ?? false)) {
        permissionsGranted = await _calendarPlugin.requestPermissions();
      }

      if (!(permissionsGranted.data ?? false)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Izin akses kalender ditolak.'),
              backgroundColor: AppColors.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      // 2. Ambil daftar kalender di HP
      final calendarsResult = await _calendarPlugin.retrieveCalendars();
      if (!calendarsResult.isSuccess ||
          calendarsResult.data == null ||
          calendarsResult.data!.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Tidak ditemukan akun kalender aktif di HP Anda. Pastikan Google Calendar/akun HP sudah terhubung.',
              ),
              backgroundColor: AppColors.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      // Filter hanya kalender yang tidak read-only
      final writableCalendars =
          calendarsResult.data!.where((c) => c.isReadOnly == false).toList();

      if (writableCalendars.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Tidak ada kalender yang dapat diubah (writable) pada perangkat ini.',
              ),
              backgroundColor: AppColors.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      final Calendar defaultCalendar = writableCalendars.firstWhere(
        (c) => c.isDefault ?? false,
        orElse: () => writableCalendars.first,
      );

      tz.Location location;
      try {
        location = tz.getLocation('Asia/Jakarta');
      } catch (_) {
        location = tz.local;
      }

      final startTZ = tz.TZDateTime.from(session.fullDate, location);
      final endTZ = tz.TZDateTime.from(
        session.fullDate.add(const Duration(hours: 4)),
        location,
      );

      // 3. Buat dan simpan agenda secara otomatis tanpa membuka UI Kalender HP
      final event = Event(
        defaultCalendar.id,
        title: 'Jadwal Setor Sampah - ${session.sessionTitle}',
        description:
            'Persiapkan sampah yang sudah dipilah sesuai kategori sebelum disetorkan ke Bank Sampah.',
        location: session.wilayah ??
            'Perumahan Taman Gading No.99, Kel. Sumber Sari, Kec. Kaliwates',
        start: startTZ,
        end: endTZ,
      );

      final createResult = await _calendarPlugin.createOrUpdateEvent(event);

      if (createResult?.isSuccess == true && createResult?.data != null) {
        setState(() {
          _activeReminderSessionIds.add(session.id);
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Pengingat (${session.dayNumber} ${session.monthYear}) berhasil disimpan ke Kalender HP!',
              ),
              backgroundColor: AppColors.primaryDark,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        final errors =
            createResult?.errors.map((e) => e.errorMessage).join(", ");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gagal menyimpan ke kalender: ${errors?.isNotEmpty == true ? errors : "Terjadi kesalahan internal"}',
              ),
              backgroundColor: AppColors.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingReminder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeSession = _activeSession;

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: const PrimaryAppBar(title: 'Jadwal Setoran'),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          setState(() => _isLoading = true);
          await _fetchScheduleData();
        },
        child: _isLoading
            ? SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                child: Column(
                  children: [
                    _buildHeroCardSkeleton(),
                    const SizedBox(height: 16),
                    _buildMonthlyScheduleSkeleton(),
                  ],
                ),
              )
            : _monthlySessions.isEmpty
                // KONDISI 1: Tidak ada jadwal aktif maupun riwayat -> Halaman kosong bersih
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: _buildEmptyPageState(),
                        ),
                      );
                    },
                  )
                // KONDISI 2 & 3: Ada jadwal aktif, atau hanya tersisa riwayat
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (activeSession != null)
                          _buildHeroScheduleCard(activeSession)
                        else
                          _buildNoUpcomingBanner(),
                        const SizedBox(height: 16),

                        // Daftar Jadwal / Riwayat Bulan Ini
                        _buildMonthlyScheduleSection(
                          isHistoryOnly: activeSession == null,
                        ),
                        const SizedBox(height: 16),

                        // Kartu Lokasi Penimbangan
                        _buildLocationCard(),
                      ],
                    ),
                  ),
      ),
    );
  }

  /// Tampilan saat halaman benar-benar kosong (tidak ada jadwal maupun riwayat)
  Widget _buildEmptyPageState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: const Icon(
                FluentIcons.calendar_empty_24_regular,
                size: 40,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Belum Ada Jadwal Setoran',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Saat ini belum ada jadwal penimbangan sampah yang aktif. Tarik ke bawah untuk menyegarkan halaman.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.subtitle,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Banner ringkas ketika seluruh jadwal bulan ini sudah selesai dan hanya tersisa riwayat
  Widget _buildNoUpcomingBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.surfaceTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              FluentIcons.calendar_clock_24_regular,
              color: AppColors.primaryDark,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tidak Ada Jadwal Mendatang',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Semua jadwal setoran telah terlewat. Anda dapat melihat riwayat jadwal di bawah ini.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.subtitle,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCardSkeleton() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: const Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 165, height: 22, borderRadius: 8),
              SkeletonBox(width: 82, height: 24, borderRadius: 20),
            ],
          ),
          SizedBox(height: 20),
          Row(
            children: [
              SkeletonBox(width: 102, height: 96, borderRadius: 16),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 110, height: 14),
                    SizedBox(height: 8),
                    SkeletonBox(width: 150, height: 24, borderRadius: 8),
                    SizedBox(height: 10),
                    SkeletonBox(
                      width: double.infinity,
                      height: 26,
                      borderRadius: 8,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18),
          SkeletonBox(width: double.infinity, height: 50, borderRadius: 14),
        ],
      ),
    );
  }

  Widget _buildMonthlyScheduleSkeleton() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 145, height: 20),
              SkeletonBox(width: 76, height: 22, borderRadius: 20),
            ],
          ),
          SizedBox(height: 16),
          SkeletonBox(width: double.infinity, height: 74, borderRadius: 14),
          SizedBox(height: 10),
          SkeletonBox(width: double.infinity, height: 74, borderRadius: 14),
        ],
      ),
    );
  }

  Widget _buildHeroScheduleCard(JadwalSetoran session) {
    final isReminderActive = _activeReminderSessionIds.contains(session.id);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          children: [
            // --- HEADER GRADASI MODERN ---
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryDark,
                    AppColors.primary,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -22,
                    top: -28,
                    child: Container(
                      width: 105,
                      height: 105,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 15,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.25),
                            ),
                          ),
                          child: const Icon(
                            FluentIcons.calendar_ltr_24_regular,
                            color: Colors.white,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jadwal Setor Sampah',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Bulan ${session.monthYear}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFD54F),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                FluentIcons.timer_24_regular,
                                size: 13,
                                color: AppColors.textDark,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                session.countdownText,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // --- KONTEN UTAMA KARTU ---
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceGrey,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.8),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Kalender Mini
                        Container(
                          width: 96,
                          padding: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.text.withValues(alpha: 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4.5),
                                decoration: const BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(13),
                                    topRight: Radius.circular(13),
                                  ),
                                ),
                                child: Text(
                                  session.dayName,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${session.dayNumber}',
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.text,
                                    height: 1.08,
                                  ),
                                ),
                              ),
                              Text(
                                session.monthYear,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.subtitle,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Detail Jam & Status Lokasi
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    FluentIcons.clock_24_regular,
                                    color: AppColors.subtitle,
                                    size: 14,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'Jam Setor Opsional',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.subtitle,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                session.timeRange,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      FluentIcons.checkmark_circle_24_filled,
                                      color: AppColors.primaryDark,
                                      size: 14,
                                    ),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Petugas siaga di lokasi',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tombol Pengingat
                  PrimaryButton(
                    text:
                        isReminderActive ? 'Hapus Pengingat' : 'Ingatkan Saya',
                    isLoading: _isSavingReminder,
                    isOutlined: isReminderActive,
                    icon: isReminderActive
                        ? FluentIcons.alert_off_24_regular
                        : FluentIcons.alert_24_filled,
                    onPressed: () => _addToDeviceCalendarDirectly(session),
                  ),

                  const SizedBox(height: 12),

                  // Catatan Pemilahan Sampah
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          FluentIcons.info_24_regular,
                          color: AppColors.primaryDark,
                          size: 18,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Pastikan sampah sudah dipilah sesuai kategori sebelum disetorkan',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyScheduleSection({required bool isHistoryOnly}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- HEADER DAFTAR JADWAL / RIWAYAT ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isHistoryOnly
                              ? FluentIcons.history_24_regular
                              : FluentIcons.calendar_day_24_regular,
                          size: 17,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            isHistoryOnly
                                ? 'Riwayat Setoran Bulan Ini'
                                : 'Jadwal Bulan Ini',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isHistoryOnly
                          ? 'Daftar sesi setoran yang telah selesai dilaksanakan'
                          : 'Diurutkan dari jadwal terdekat & mendatang',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.subtitle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isHistoryOnly
                      ? AppColors.neutralLight
                      : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isHistoryOnly
                      ? '${_monthlySessions.length} Riwayat'
                      : '${_monthlySessions.length} Setoran',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isHistoryOnly
                        ? AppColors.subtitle
                        : AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Column(
            children: _monthlySessions.map((session) {
              final isSelected = session.id == _selectedSessionId;
              final isCompleted = session.isCompleted;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: InkWell(
                  onTap: isCompleted
                      ? null
                      : () {
                          setState(() {
                            _selectedSessionId = session.id;
                          });
                        },
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? AppColors.surfaceGrey.withValues(alpha: 0.7)
                          : (isSelected
                              ? AppColors.surfaceTint
                              : Colors.white),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCompleted
                            ? AppColors.border.withValues(alpha: 0.7)
                            : (isSelected
                                ? AppColors.primary
                                : AppColors.border),
                        width: isSelected && !isCompleted ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Tanggal Pill Sisi Kiri
                        Container(
                          width: 48,
                          height: 52,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? AppColors.neutralLight
                                : (isSelected
                                    ? AppColors.primary
                                    : AppColors.primarySoft),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                session.dayNumber.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                  color: isCompleted
                                      ? AppColors.subtitle
                                      : (isSelected
                                          ? Colors.white
                                          : AppColors.primaryDark),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                session.dayName.length >= 3
                                    ? session.dayName
                                        .substring(0, 3)
                                        .toUpperCase()
                                    : session.dayName.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: isCompleted
                                      ? AppColors.subtitle
                                      : (isSelected
                                          ? Colors.white.withValues(alpha: 0.9)
                                          : AppColors.primaryDark),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Informasi Sesi (Wrapped dengan Expanded agar TIDAK overflow)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      session.sessionTitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        height: 1.25,
                                        color: isCompleted
                                            ? AppColors.subtitle
                                            : AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isCompleted
                                          ? AppColors.neutralLight
                                          : const Color(0xFFFFD54F),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      session.countdownText,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: isCompleted
                                            ? AppColors.subtitle
                                            : AppColors.textDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${session.dayNumber.toString().padLeft(2, '0')} ${session.monthYear}',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: isCompleted
                                      ? AppColors.subtitle
                                      : AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${session.dayName} • ${session.timeRange}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: isCompleted
                                      ? AppColors.hint
                                      : AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Indikator Status / Radio Selection
                        if (isCompleted)
                          const Icon(
                            FluentIcons.checkmark_circle_24_filled,
                            size: 22,
                            color: AppColors.primary,
                          )
                        else
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.hint,
                                width: isSelected ? 2 : 1.5,
                              ),
                            ),
                            child: isSelected
                                ? Center(
                                    child: Container(
                                      width: 11,
                                      height: 11,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AppColors.text.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  FluentIcons.location_24_filled,
                  color: AppColors.danger,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lokasi Penimbangan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Perumahan Taman Gading No.99, Kel. Sumber Sari, Kec. Kaliwates',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.subtitle,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Membuka rute lokasi di Peta...'),
                      ),
                    );
                  },
                  icon: const Icon(
                    FluentIcons.map_24_regular,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
                  label: const Text(
                    'Buka Peta',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Menghubungi PJ via WhatsApp...'),
                      ),
                    );
                  },
                  icon: const Icon(
                    FluentIcons.chat_24_regular,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
                  label: const Text(
                    'Hubungi PJ',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primarySoft,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}