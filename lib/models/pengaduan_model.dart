import '../services/api_service.dart';

class PengaduanModel {
  final int id;
  final String kategori;
  final String kategoriLabel;
  final String judul;
  final String deskripsi;
  final String? fotoUrl;
  final String status;
  final String statusLabel;
  final String? tanggapanAdmin;
  final String? tanggal;

  PengaduanModel({
    required this.id,
    required this.kategori,
    required this.kategoriLabel,
    required this.judul,
    required this.deskripsi,
    this.fotoUrl,
    required this.status,
    required this.statusLabel,
    this.tanggapanAdmin,
    this.tanggal,
  });

  static const Map<String, String> _kategoriFallback = {
    'layanan_petugas': 'Layanan Petugas',
    'jadwal_lokasi': 'Jadwal & Lokasi',
    'jenis_harga': 'Jenis & Harga Sampah',
    'kendala_aplikasi': 'Kendala Aplikasi',
    'saran_masukan': 'Saran & Masukan',
    'lainnya': 'Lainnya',
  };

  static const Map<String, String> _statusFallback = {
    'menunggu': 'Menunggu',
    'diproses': 'Diproses',
    'selesai': 'Selesai',
    'ditolak': 'Ditolak',
  };

  factory PengaduanModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? 'menunggu').toString().trim();
    final rawKategori = (json['kategori'] ?? 'lainnya').toString().trim();

    final apiKategoriLabel = json['kategori_label']?.toString().trim() ?? '';
    final apiStatusLabel = json['status_label']?.toString().trim() ?? '';
    final rawFoto = json['foto_url']?.toString().trim() ?? '';
    final rawTanggapan = json['tanggapan_admin']?.toString().trim() ?? '';
    final rawTanggal =
        (json['created_at'] ?? json['tanggal'])?.toString().trim() ?? '';

    return PengaduanModel(
      id: int.tryParse('${json['id_pengaduan'] ?? json['id'] ?? 0}') ?? 0,
      kategori: rawKategori,
      kategoriLabel: apiKategoriLabel.isNotEmpty
          ? apiKategoriLabel
          : (_kategoriFallback[rawKategori] ?? rawKategori),
      judul: (json['judul'] ?? '').toString(),
      deskripsi: (json['deskripsi'] ?? '').toString(),
      fotoUrl: rawFoto.isNotEmpty ? ApiService.fixImageUrl(rawFoto) : null,
      status: rawStatus,
      statusLabel: apiStatusLabel.isNotEmpty
          ? apiStatusLabel
          : (_statusFallback[rawStatus] ?? rawStatus),
      tanggapanAdmin: rawTanggapan.isNotEmpty ? rawTanggapan : null,
      tanggal: rawTanggal.isNotEmpty ? rawTanggal : null,
    );
  }
}