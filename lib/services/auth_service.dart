import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  // 1. PERBAIKI TIPE DATA RETURN MAP
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await ApiService.post(
        'login',
        body: jsonEncode({'username': username, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final responseData = data['data'];
        final token = responseData['token'];
        final userJson = responseData['user'];

        // AMBIL id_warga DARI userJson['profil']
        final idWarga =
            userJson['profil']?['id_warga']?.toString() ??
            userJson['id_warga']?.toString() ??
            userJson['warga']?['id_warga']?.toString();

        debugPrint('=== DEBUG LOGIN ===');
        debugPrint('Token: $token');
        debugPrint('ID Warga yang didapat dari API: $idWarga');

        // SIMPAN KE SHARED PREFERENCES
        final prefs = await SharedPreferences.getInstance();
        if (token != null) {
          await prefs.setString('auth_token', token);
        }
        if (idWarga != null) {
          await prefs.setString('id_warga', idWarga);
          debugPrint('ID Warga berhasil disimpan ke SharedPreferences: $idWarga');
        } else {
          debugPrint('PERINGATAN: id_warga bernilai NULL saat login!');
        }

        // Buat UserModel terlebih dahulu
        final userModel = UserModel.fromJson(userJson);

        // Simpan avatar_url dari UserModel jika ada
        if (userModel.avatarUrl != null && userModel.avatarUrl!.isNotEmpty) {
          await prefs.setString('avatar_url', userModel.avatarUrl!);
        } else {
          await prefs.remove('avatar_url');
        }

        // ✅ SIMPAN nama_warga & saldo awal (FIX)
        final namaWarga = userModel.profil?.nama;
        if (namaWarga != null && namaWarga.isNotEmpty) {
          await prefs.setString('nama_warga', namaWarga);
        } else {
          await prefs.remove('nama_warga');
        }

        final saldo = userModel.profil?.saldo;
        if (saldo != null) {
          await prefs.setDouble('saldo', saldo);
        } else {
          await prefs.remove('saldo');
        }

        return {'success': true, 'token': token, 'user': userModel};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login gagal'};
      }
    } catch (e) {
      debugPrint('Error Login Exception: $e');
      return {'success': false, 'message': 'Koneksi error: $e'};
    }
  }

  // 2. REGISTER
  Future<Map<String, dynamic>> register(Map<String, dynamic> request) async {
    try {
      final response = await ApiService.post(
        'register-warga',
        body: jsonEncode(request),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        final responseData = data['data'];
        final token = responseData['token'];
        final userJson = responseData['user'];

        final idWarga =
            userJson['profil']?['id_warga']?.toString() ??
            userJson['id_warga']?.toString() ??
            responseData['warga']?['id_warga']?.toString();

        final prefs = await SharedPreferences.getInstance();
        if (token != null) await prefs.setString('auth_token', token);
        if (idWarga != null) await prefs.setString('id_warga', idWarga);

        final userModel = UserModel.fromJson(userJson);

        if (userModel.avatarUrl != null && userModel.avatarUrl!.isNotEmpty) {
          await prefs.setString('avatar_url', userModel.avatarUrl!);
        } else {
          await prefs.remove('avatar_url');
        }

        // ✅ SIMPAN nama_warga & saldo awal (FIX)
        final namaWarga = userModel.profil?.nama;
        if (namaWarga != null && namaWarga.isNotEmpty) {
          await prefs.setString('nama_warga', namaWarga);
        } else {
          await prefs.remove('nama_warga');
        }

        final saldo = userModel.profil?.saldo;
        if (saldo != null) {
          await prefs.setDouble('saldo', saldo);
        } else {
          await prefs.remove('saldo');
        }

        return {
          'success': true,
          'message': data['message'],
          'token': token,
          'user': userModel,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registrasi gagal',
        };
      }
    } catch (e) {
      debugPrint('Error Register Exception: $e');
      return {'success': false, 'message': 'Koneksi error: $e'};
    }
  }
}