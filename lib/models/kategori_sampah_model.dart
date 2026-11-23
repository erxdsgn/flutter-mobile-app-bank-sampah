class KategoriSampahModel {
  final int idKategori;
  final String namaKategori;
  final String satuan;
  final double hargaSatuan;

  KategoriSampahModel({
    required this.idKategori,
    required this.namaKategori,
    required this.satuan,
    required this.hargaSatuan,
  });

  factory KategoriSampahModel.fromJson(Map<String, dynamic> json) {
    // --- ID (robust: int, double, num, string) ---
    final rawId = json['id_kategori'] ?? json['id'] ?? 0;
    final id = _parseId(rawId);

    // --- Nama ---
    final nama = (json['nama_kategori'] ?? json['nama'] ?? json['name'] ?? '')
        .toString();

    // --- Satuan ---
    final satuan = (json['satuan'] ?? json['unit'] ?? 'kg').toString();

    // --- Harga (robust: num, string, format Rp/ribuan) ---
    final rawHarga = json['harga_satuan'] ??
        json['harga'] ??
        json['nominal'] ??
        json['price'] ??
        0;
    final harga = _parseRupiah(rawHarga);

    return KategoriSampahModel(
      idKategori: id,
      namaKategori: nama,
      satuan: satuan,
      hargaSatuan: harga,
    );
  }

  /// Parsing ID yang aman dari int / double ("1.0") / num / string
  static int _parseId(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt(); // tangani 1.0
    final s = value.toString().trim();
    if (s.isEmpty) return 0;
    final asInt = int.tryParse(s);
    if (asInt != null) return asInt;
    final asDouble = double.tryParse(s);
    if (asDouble != null) return asDouble.toInt();
    return 0;
  }

  /// Parsing harga yang aman dari num / string berformat
  static double _parseRupiah(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) {
      String s = value.trim().replaceAll('Rp', '').replaceAll(' ', '');
      if (s.contains('.') && s.contains(',')) {
        // 5.000,50 -> 5000.50
        s = s.replaceAll('.', '').replaceAll(',', '.');
      } else if (s.contains('.')) {
        // 5.000 -> 5000 (jika 3 digit di belakang titik = ribuan)
        final parts = s.split('.');
        if (parts.last.length == 3) s = s.replaceAll('.', '');
      } else if (s.contains(',')) {
        s = s.replaceAll(',', '.');
      }
      return double.tryParse(s) ?? 0.0;
    }
    return 0.0;
  }

  @override
  bool operator ==(Object other) =>
      other is KategoriSampahModel && other.idKategori == idKategori;

  @override
  int get hashCode => idKategori.hashCode;
}