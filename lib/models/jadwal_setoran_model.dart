class JadwalSetoran {
  final String id;
  final String sessionTitle;
  final String dayName;
  final int dayNumber;
  final String monthYear;
  final DateTime fullDate;
  final String timeRange;
  final String countdownText;
  final bool isCompleted;
  final String? wilayah;
  final int? kuotaMaksimal;
  final String? keterangan;
  final String status;

  JadwalSetoran({
    required this.id,
    required this.sessionTitle,
    required this.dayName,
    required this.dayNumber,
    required this.monthYear,
    required this.fullDate,
    required this.timeRange,
    required this.countdownText,
    required this.isCompleted,
    this.wilayah,
    this.kuotaMaksimal,
    this.keterangan,
    required this.status,
  });

  factory JadwalSetoran.fromJson(Map<String, dynamic> json) {
    final rawDate = json['fullDate']?.toString() ?? '';
    DateTime parsedDate;

    if (rawDate.isNotEmpty) {
      // 1. Coba parse standar
      final tryParse = DateTime.tryParse(rawDate);
      if (tryParse != null) {
        parsedDate = DateTime(
          tryParse.year,
          tryParse.month,
          tryParse.day,
          tryParse.hour,
          tryParse.minute,
        );
      } else {
        // 2. Jika gagal, coba ambil angkanya secara manual (Regex)
        // Mendukung format "2026-08-01 08:00:00" atau "01-08-2026"
        final match = RegExp(r'(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})').firstMatch(rawDate);
        if (match != null) {
          parsedDate = DateTime(
            int.parse(match.group(1)!), // Tahun
            int.parse(match.group(2)!), // Bulan
            int.parse(match.group(3)!), // Tanggal
            int.parse(match.group(4)!), // Jam
            int.parse(match.group(5)!), // Menit
          );
        } else {
          // 3. Jika benar-benar tidak dikenali, baru gunakan hari ini
          parsedDate = DateTime.now();
        }
      }
    } else {
      parsedDate = DateTime.now();
    }

    return JadwalSetoran(
      id: (json['id'] ?? json['id_jadwal'])?.toString() ?? '',
      sessionTitle: json['sessionTitle']?.toString() ?? '',
      dayName: json['dayName']?.toString() ?? '',
      dayNumber: json['dayNumber'] is int
          ? json['dayNumber']
          : int.tryParse(json['dayNumber']?.toString() ?? '0') ?? 0,
      monthYear: json['monthYear']?.toString() ?? '',
      fullDate: parsedDate,
      timeRange: json['timeRange']?.toString() ?? '',
      countdownText: json['countdownText']?.toString() ?? '',
      isCompleted: json['isCompleted'] == true ||
          json['isCompleted'] == 1 ||
          json['isCompleted'] == '1',
      wilayah: json['wilayah']?.toString(),
      kuotaMaksimal: json['kuotaMaksimal'] != null
          ? (json['kuotaMaksimal'] is int
              ? json['kuotaMaksimal']
              : int.tryParse(json['kuotaMaksimal'].toString()))
          : null,
      keterangan: json['keterangan']?.toString(),
      status: json['status']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sessionTitle': sessionTitle,
      'dayName': dayName,
      'dayNumber': dayNumber,
      'monthYear': monthYear,
      'fullDate': fullDate.toIso8601String(),
      'timeRange': timeRange,
      'countdownText': countdownText,
      'isCompleted': isCompleted,
      'wilayah': wilayah,
      'kuotaMaksimal': kuotaMaksimal,
      'keterangan': keterangan,
      'status': status,
    };
  }
}