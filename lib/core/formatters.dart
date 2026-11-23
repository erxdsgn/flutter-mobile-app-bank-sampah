/// Helper format tampilan. Ditulis manual (tanpa package intl) sehingga tidak
/// perlu initializeDateFormatting('id_ID') di main.dart.
class Formatters {
  Formatters._();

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

  /// 3.0 -> "3", 2.5 -> "2,5", 2.255 -> "2,26" (maks. 2 desimal)
  static String angka(double value) {
    final r = double.parse(value.toStringAsFixed(2));
    if (r % 1 == 0) return r.toInt().toString();
    return r.toString().replaceAll('.', ',');
  }

  /// (3, 'kg') -> "3kg", (1, 'unit') -> "1 unit"
  static String jumlah(double value, String satuan) {
    final s = satuan.trim();
    final rapat = s.toLowerCase() == 'kg' || s.toLowerCase() == 'g';
    return rapat ? '${angka(value)}$s' : '${angka(value)} $s';
  }

  /// Membaca angka dari input pengguna; koma dianggap titik desimal.
  static double? parseAngka(String? text) {
    if (text == null) return null;
    final cleaned = text.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  /// Memformat nomor rekening agar berjarak setiap 4 digit (Contoh: "88992020" -> "8899  2020")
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
  /// Contoh: "Erix Agung Wibowo" -> "Erix Agung W."
  static String formatNamaRingkas(String name, {int maxCharLimit = 16}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '-';

    // Jika total panjang nama sudah muat, tampilkan utuh semuanya
    if (trimmed.length <= maxCharLimit) return trimmed;

    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length <= 1) return trimmed;

    final List<String> resultParts = [];
    int currentLength = 0;
    bool startAbbreviating = false;

    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      if (word.isEmpty) continue;

      // Kata pertama SELALU ditulis utuh
      if (i == 0) {
        resultParts.add(word);
        currentLength += word.length;
        continue;
      }

      // Perkiraan total panjang jika kata ini dimasukkan utuh
      final remainingWordsCount = words.length - 1 - i;
      final estimatedLengthIfFull =
          currentLength + 1 + word.length + (remainingWordsCount * 3);

      // Jika belum harus disingkat dan masih muat dalam batas limit
      if (!startAbbreviating && estimatedLengthIfFull <= maxCharLimit) {
        resultParts.add(word);
        currentLength += 1 + word.length;
      } else {
        // Jika tidak muat, ubah kata ini dan seterusnya menjadi inisial
        startAbbreviating = true;
        resultParts.add('${word[0].toUpperCase()}.');
        currentLength += 3;
      }
    }

    return resultParts.join(' ');
  }
}
