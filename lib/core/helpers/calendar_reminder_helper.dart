import 'package:device_calendar/device_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class ReminderResult {
  final bool success;
  final String message;

  const ReminderResult({required this.success, required this.message});
}

class CalendarReminderHelper {
  CalendarReminderHelper._();

  static final DeviceCalendarPlugin _plugin = DeviceCalendarPlugin();
  static const String _prefKeyPrefix = 'calendar_event_';
  static bool _tzInitialized = false;

  static void ensureTimeZonesInitialized() {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    _tzInitialized = true;
  }

  static Future<String?> getEventId(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_prefKeyPrefix$sessionId');
  }

  static Future<void> _saveEventId(String sessionId, String eventId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefKeyPrefix$sessionId', eventId);
  }

  static Future<void> _removeEventId(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefKeyPrefix$sessionId');
  }

  static Future<({bool granted, String? calendarId, String? error})>
      _ensurePermissionAndCalendar() async {
    var perm = await _plugin.hasPermissions();
    if (!perm.isSuccess || !(perm.data ?? false)) {
      perm = await _plugin.requestPermissions();
    }
    if (!(perm.data ?? false)) {
      return (
        granted: false,
        calendarId: null,
        error: 'Izin akses kalender ditolak.',
      );
    }

    final calendarsResult = await _plugin.retrieveCalendars();
    if (!calendarsResult.isSuccess ||
        calendarsResult.data == null ||
        calendarsResult.data!.isEmpty) {
      return (
        granted: true,
        calendarId: null,
        error: 'Tidak ditemukan akun kalender aktif di HP Anda.',
      );
    }

    final writable = calendarsResult.data!
        .where((c) => c.isReadOnly == false)
        .toList();
    if (writable.isEmpty) {
      return (
        granted: true,
        calendarId: null,
        error: 'Tidak ada kalender yang dapat diubah pada perangkat ini.',
      );
    }

    final defaultCal = writable.firstWhere(
      (c) => c.isDefault ?? false,
      orElse: () => writable.first,
    );
    return (granted: true, calendarId: defaultCal.id, error: null);
  }

  static Future<ReminderResult> addReminder({
    required String sessionId,
    required String title,
    required String description,
    required String location,
    required DateTime start,
    String? timeRange,
    Duration defaultDuration = const Duration(hours: 4),
  }) async {
    ensureTimeZonesInitialized();

    final ctx = await _ensurePermissionAndCalendar();
    if (!ctx.granted || ctx.calendarId == null) {
      return ReminderResult(success: false, message: ctx.error!);
    }

    // 1. Ambil waktu mulai lokal (misal jam 08:00)
    final localStart = start;

    // 2. Tentukan waktu selesai
    DateTime localEnd;
    if (timeRange != null && timeRange.contains('-')) {
      try {
        final parts = timeRange.split('-');
        String endString = parts[1].trim().split(' ')[0];
        endString = endString.replaceAll('.', ':');
        final endParts = endString.split(':');
        
        final endHour = int.parse(endParts[0].trim());
        final endMinute = int.parse(endParts[1].trim());
        
        localEnd = DateTime(
          localStart.year, 
          localStart.month, 
          localStart.day,
          endHour, endMinute, 0,
        );
        
        if (localEnd.isBefore(localStart)) {
          localEnd = localEnd.add(const Duration(days: 1));
        }
      } catch (_) {
        localEnd = localStart.add(defaultDuration);
      }
    } else {
      localEnd = localStart.add(defaultDuration);
    }

    // [CARA 1] 3. Ubah kedua waktu menjadi UTC dan bungkus dengan TZDateTime UTC
    final utcStart = localStart.toUtc();
    final utcEnd = localEnd.toUtc();

    final startTZ = tz.TZDateTime.from(utcStart, tz.UTC);
    final endTZ = tz.TZDateTime.from(utcEnd, tz.UTC);

    final event = Event(
      ctx.calendarId!,
      title: title,
      description: description,
      location: location,
      start: startTZ, // Sudah TZDateTime
      end: endTZ,     // Sudah TZDateTime
      reminders: [Reminder(minutes: 30)],
    );

    final result = await _plugin.createOrUpdateEvent(event);
    if (result?.isSuccess == true && result?.data != null) {
      await _saveEventId(sessionId, result!.data!);
      return const ReminderResult(
        success: true,
        message: 'Pengingat berhasil disimpan ke Kalender HP!',
      );
    }

    final errors = result?.errors.map((e) => e.errorMessage).join(', ');
    return ReminderResult(
      success: false,
      message: 'Gagal menyimpan ke kalender: ${errors?.isNotEmpty == true ? errors : "Terjadi kesalahan internal"}',
    );
  }

  static Future<ReminderResult> removeReminder(String sessionId) async {
    final eventId = await getEventId(sessionId);
    if (eventId == null) {
      await _removeEventId(sessionId);
      return const ReminderResult(
        success: true,
        message: 'Pengingat setoran dibatalkan.',
      );
    }

    final ctx = await _ensurePermissionAndCalendar();
    if (!ctx.granted || ctx.calendarId == null) {
      return ReminderResult(
        success: false,
        message: ctx.error ?? 'Tidak dapat mengakses kalender.',
      );
    }

    final deleteResult = await _plugin.deleteEvent(ctx.calendarId!, eventId);
    if (deleteResult?.isSuccess == true) {
      await _removeEventId(sessionId);
      return const ReminderResult(
        success: true,
        message: 'Pengingat setoran dibatalkan.',
      );
    }

    final errors = deleteResult?.errors.map((e) => e.errorMessage).join(', ') ?? '';
    final lower = errors.toLowerCase();
    final notFound = lower.contains('not found') ||
        lower.contains('no event') ||
        lower.contains('does not exist');

    if (notFound) {
      await _removeEventId(sessionId);
      return const ReminderResult(
        success: true,
        message: 'Pengingat sudah tidak ada di kalender.',
      );
    }

    return ReminderResult(
      success: false,
      message: 'Gagal menghapus dari kalender: ${errors.isNotEmpty ? errors : "Terjadi kesalahan"}',
    );
  }

  static Future<bool> hasReminder(String sessionId) async {
    return (await getEventId(sessionId)) != null;
  }

  static Future<Set<String>> verifyActiveReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final allIds = prefs
        .getKeys()
        .where((k) => k.startsWith(_prefKeyPrefix))
        .map((k) => k.substring(_prefKeyPrefix.length))
        .toSet();

    if (allIds.isEmpty) return {};

    final ctx = await _ensurePermissionAndCalendar();
    if (!ctx.granted || ctx.calendarId == null) return allIds;

    final now = DateTime.now();
    final eventsResult = await _plugin.retrieveEvents(
      ctx.calendarId!,
      RetrieveEventsParams(
        startDate: now.subtract(const Duration(days: 365)),
        endDate: now.add(const Duration(days: 365)),
      ),
    );

    if (eventsResult?.isSuccess != true || eventsResult?.data == null) {
      return allIds;
    }

    final existingEventIds = eventsResult!.data!
        .map((e) => e.eventId)
        .whereType<String>()
        .toSet();

    final valid = <String>{};
    for (final sid in allIds) {
      final eid = prefs.getString('$_prefKeyPrefix$sid');
      if (eid != null && existingEventIds.contains(eid)) {
        valid.add(sid);
      } else {
        await prefs.remove('$_prefKeyPrefix$sid');
      }
    }
    return valid;
  }

  static Future<Set<String>> loadAllActiveSessionIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs
        .getKeys()
        .where((k) => k.startsWith(_prefKeyPrefix))
        .map((k) => k.substring(_prefKeyPrefix.length))
        .toSet();
  }
}