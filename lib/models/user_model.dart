class UserModel {
  final int id;
  final String username;
  final String email;
  final String role;
  final String? avatarUrl;
  final WargaModel? profil;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.profil,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'warga',
      avatarUrl: json['avatar_url'] as String?,
      profil: json['profil'] != null
          ? WargaModel.fromJson(json['profil'])
          : null,
    );
  }
}

class WargaModel {
  final String idWarga;
  final String nik;
  final String nama;
  final String? noHp;
  final String? alamat;
  final double saldo;
  final String namaBankEwallet;
  final String nomorRekening;
  final String namaPemilikRekening;
  final String statusRekening;

  WargaModel({
    required this.idWarga,
    required this.nik,
    required this.nama,
    this.noHp,
    this.alamat,
    required this.saldo,
    this.namaBankEwallet = '',
    this.nomorRekening = '',
    this.namaPemilikRekening = '',
    required this.statusRekening,
  });

  factory WargaModel.fromJson(Map<String, dynamic> json) {
    return WargaModel(
      idWarga: json['id_warga']?.toString() ?? '',
      nik: json['nik']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      noHp: json['no_hp']?.toString(),
      alamat: json['alamat']?.toString(),
      // Robust: dukung beberapa nama field & format angka
      saldo: _parseSaldo(
        json['saldo'] ?? json['balance'] ?? json['wallet_saldo'] ?? 0,
      ),
      namaBankEwallet: json['nama_bank_ewallet']?.toString() ?? '',
      nomorRekening: json['nomor_rekening']?.toString() ?? '',
      namaPemilikRekening: json['nama_pemilik_rekening']?.toString() ?? '',
      statusRekening: json['status_rekening']?.toString() ?? 'unverified',
    );
  }

  /// Parsing saldo yang aman dari num / string berformat Rp
  static double _parseSaldo(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      String s = value.trim().replaceAll('Rp', '').replaceAll(' ', '');
      if (s.isEmpty) return 0.0;
      if (s.contains('.') && s.contains(',')) {
        s = s.replaceAll('.', '').replaceAll(',', '.');
      } else if (s.contains('.')) {
        final parts = s.split('.');
        if (parts.last.length == 3) s = s.replaceAll('.', '');
      } else if (s.contains(',')) {
        s = s.replaceAll(',', '.');
      }
      return double.tryParse(s) ?? 0.0;
    }
    return 0.0;
  }
}