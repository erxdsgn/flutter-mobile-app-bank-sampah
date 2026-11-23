class RegisterRequest {
  final String nama;
  final String nik;
  final String noHp;
  final int jumlahAnggotaKeluarga;
  final String email;
  final String alamat;
  final String password;

  const RegisterRequest({
    required this.nama,
    required this.nik,
    required this.noHp,
    required this.jumlahAnggotaKeluarga,
    required this.email,
    required this.alamat,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'nama': nama.trim(),
      'nik': nik.trim(),
      'no_hp': noHp.trim(),
      'jumlah_anggota_keluarga': jumlahAnggotaKeluarga,
      'email': email.trim().toLowerCase(),
      'alamat': alamat.trim(),
      'password': password,
    };
  }
}