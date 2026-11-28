import 'package:flutter/services.dart';

/// Helper format tampilan & aturan satuan. Ditulis manual (tanpa package intl)
/// sehingga tidak perlu initializeDateFormatting('id_ID') di main.dart.
class Formatters {
  Formatters._();

  // ===========================================================================
  // ATURAN SATUAN (BATAS MAKSIMAL & DESIMAL)
  // ===========================================================================

  /// Daftar satuan yang mengizinkan angka desimal (koma/titik)
  static const Set<String> _satuanDesimal = {'kg', 'liter'};

  /// Batas maksimal TOTAL per satuan dalam satu kali transaksi setoran
  static const Map<String, double> _maxTotalPerSatuan = {
    'kg': 100.0,
    'liter': 100.0,
    'pcs': 500.0,
    'unit': 50.0,
    'set': 50.0,
  };

  /// Batas maksimal PER JENIS/KATEGORI dalam satu kali input
  static const Map<String, double> _maxPerJenisSatuan = {
    'kg': 50.0,
    'liter': 50.0,
    'pcs': 250.0,
    'unit': 30.0,
    'set': 30.0,
  };

  /// Mengecek apakah satuan boleh menggunakan desimal (hanya kg & liter)
  static bool bolehDesimal(String satuan) =>
      _satuanDesimal.contains(satuan.toLowerCase().trim());

  /// Mengambil batas maksimal TOTAL setoran untuk satuan tertentu (default 100)
  static double maxTotalSetoran(String satuan) =>
      _maxTotalPerSatuan[satuan.toLowerCase().trim()] ?? 100.0;

  /// Mengambil batas maksimal PER JENIS untuk satuan tertentu (default 50)
  static double maxPerJenis(String satuan) =>
      _maxPerJenisSatuan[satuan.toLowerCase().trim()] ?? 50.0;

  /// InputFormatter otomatis: izinkan koma/titik jika kg/liter, hanya angka bulat jika lainnya
  static List<TextInputFormatter> inputFormattersSatuan(String satuan) {
    if (bolehDesimal(satuan)) {
      return [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    }
    return [FilteringTextInputFormatter.digitsOnly];
  }

  /// KeyboardType otomatis: tampilkan tombol desimal hanya untuk kg/liter
  static TextInputType keyboardTypeSatuan(String satuan) {
    return TextInputType.numberWithOptions(decimal: bolehDesimal(satuan));
  }

  // ===========================================================================
  // FORMATTER TANGGAL, UANG, & ANGKA
  // ===========================================================================

  static const List<String> _bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// 21000 -> "Rp21.000"
  static String rupiah(double value) {
    final n = value.round();
    final digits = n.abs().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return '${n < 0 ? '-' : ''}Rp$digits';
  }

  /// DateTime -> "07 Agustus 2026"
  static String tanggal(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_bulan[d.month - 1]} ${d.year}';

  /// Parse string tanggal dari database menjadi DateTime.
  static DateTime? parseTanggal(String? raw) {
    if (raw == null) return null;
    final s = raw.trim();
    if (s.isEmpty) return null;

    final iso = DateTime.tryParse(s.replaceFirst(' ', 'T'));
    if (iso != null) return iso;

    final m = RegExp(
      r'^(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})(?:[ T](\d{1,2}):(\d{2})(?::(\d{2}))?)?$',
    ).firstMatch(s);
    if (m != null) {
      final d = int.parse(m.group(1)!);
      final mo = int.parse(m.group(2)!);
      final y = int.parse(m.group(3)!);
      final h = int.tryParse(m.group(4) ?? '') ?? 0;
      final mi = int.tryParse(m.group(5) ?? '') ?? 0;
      final se = int.tryParse(m.group(6) ?? '') ?? 0;
      return DateTime(y, mo, d, h, mi, se);
    }
    return null;
  }

  /// String tanggal DB -> "07 Agustus 2026". Fallback ke string asli jika gagal.
  static String tanggalDariDb(String? raw, {String fallback = ''}) {
    final d = parseTanggal(raw);
    if (d == null) {
      return raw?.trim().isNotEmpty == true ? raw!.trim() : fallback;
    }
    return tanggal(d);
  }

  /// String tanggal DB -> "07 Agustus 2026 • 14:30".
  static String tanggalJamDariDb(String? raw, {String fallback = ''}) {
    final d = parseTanggal(raw);
    if (d == null) {
      return raw?.trim().isNotEmpty == true ? raw!.trim() : fallback;
    }
    final adaJam = d.hour != 0 || d.minute != 0 || d.second != 0;
    if (!adaJam) return tanggal(d);
    final jam = d.hour.toString().padLeft(2, '0');
    final menit = d.minute.toString().padLeft(2, '0');
    return '${tanggal(d)} • $jam:$menit';
  }

  /// 3.0 -> "3", 2.5 -> "2,5", 2.255 -> "2,26" (maks. 2 desimal)
  static String angka(double value) {
    final r = double.parse(value.toStringAsFixed(2));
    if (r % 1 == 0) return r.toInt().toString();
    return r.toString().replaceAll('.', ',');
  }

  /// (3, 'kg') -> "3kg", (1, 'unit') -> "1 unit"
  /// Jika satuan bukan kg/liter (misal pcs/unit/set), otomatis dibulatkan ke bilangan bulat.
  static String jumlah(double value, String satuan) {
    final s = satuan.trim();
    final nilaiTampil = bolehDesimal(s) ? angka(value) : value.round().toString();
    final rapat = s.toLowerCase() == 'kg' || s.toLowerCase() == 'g';
    return rapat ? '$nilaiTampil$s' : '$nilaiTampil $s';
  }

  /// Membaca angka dari input pengguna; koma dianggap titik desimal.
  static double? parseAngka(String? text) {
    if (text == null) return null;
    final cleaned = text.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  /// Memformat nomor rekening agar berjarak setiap 4 digit
  static String rekening(String raw) {
    final clean = raw.replaceAll(RegExp(r'\D'), '');
    if (clean.isEmpty) return '-';

    final buffer = StringBuffer();
    for (int i = 0; i < clean.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write('  ');
      }
      buffer.write(clean[i]);
    }
    return buffer.toString();
  }

  /// Menyingkat nama secara cerdas agar pas di struk dan kartu transaksi.
  static String formatNamaRingkas(String name, {int maxCharLimit = 16}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '-';

    if (trimmed.length <= maxCharLimit) return trimmed;

    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length <= 1) return trimmed;

    final List<String> resultParts = [];
    int currentLength = 0;
    bool startAbbreviating = false;

    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      if (word.isEmpty) continue;

      if (i == 0) {
        resultParts.add(word);
        currentLength += word.length;
        continue;
      }

      final remainingWordsCount = words.length - 1 - i;
      final estimatedLengthIfFull =
          currentLength + 1 + word.length + (remainingWordsCount * 3);

      if (!startAbbreviating && estimatedLengthIfFull <= maxCharLimit) {
        resultParts.add(word);
        currentLength += 1 + word.length;
      } else {
        startAbbreviating = true;
        resultParts.add('${word[0].toUpperCase()}.');
        currentLength += 3;
      }
    }

    return resultParts.join(' ');
  }
}