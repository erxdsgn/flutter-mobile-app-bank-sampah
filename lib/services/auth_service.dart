import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  // 1. LOGIN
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

        final idWarga =
            userJson['profil']?['id_warga']?.toString() ??
            userJson['id_warga']?.toString() ??
            userJson['warga']?['id_warga']?.toString();

        debugPrint('=== DEBUG LOGIN ===');
        debugPrint('Token: $token');
        debugPrint('ID Warga yang didapat dari API: $idWarga');

        final prefs = await SharedPreferences.getInstance();
        if (token != null) {
          await prefs.setString('auth_token', token);
        }
        if (idWarga != null) {
          await prefs.setString('id_warga', idWarga);
          debugPrint(
            'ID Warga berhasil disimpan ke SharedPreferences: $idWarga',
          );
        } else {
          debugPrint('PERINGATAN: id_warga bernilai NULL saat login!');
        }

        final userModel = UserModel.fromJson(userJson);

        if (userModel.avatarUrl != null && userModel.avatarUrl!.isNotEmpty) {
          await prefs.setString('avatar_url', userModel.avatarUrl!);
        } else {
          await prefs.remove('avatar_url');
        }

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
        return {
          'success': false,
          'message': data['message'] ?? 'Login gagal',
          'requiresVerification': data['requires_verification'] == true,
          'email': data['email']?.toString(),
        };
      }
    } catch (e) {
      debugPrint('Error Login Exception: $e');
      return {'success': false, 'message': 'Koneksi error: $e'};
    }
  }

  // 2. REGISTER (Tidak menyimpan token sebelum konfirmasi email)
  Future<Map<String, dynamic>> register(Map<String, dynamic> request) async {
    try {
      final response = await ApiService.post(
        'register-warga',
        body: jsonEncode(request),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        final responseData = data['data'] ?? {};
        return {
          'success': true,
          'message':
              data['message'] ??
              'Registrasi berhasil. Silakan konfirmasi email Anda.',
          'email':
              responseData['email']?.toString() ?? request['email']?.toString(),
          'requiresVerification': responseData['requires_verification'] ?? true,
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

  // 3. CEK STATUS KONFIRMASI EMAIL & AMBIL TOKEN JIKA SUDAH TERKONFIRMASI
  Future<Map<String, dynamic>> checkEmailVerificationStatus({
    required String email,
  }) async {
    try {
      final response = await ApiService.post(
        'email/check-status',
        body: jsonEncode({'email': email.trim().toLowerCase()}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['verified'] == true) {
        final responseData = data['data'];
        final token = responseData['token'];
        final userJson = responseData['user'];
        final userModel = UserModel.fromJson(userJson);

        final idWarga =
            userJson['profil']?['id_warga']?.toString() ??
            userJson['id_warga']?.toString() ??
            userJson['warga']?['id_warga']?.toString();

        final prefs = await SharedPreferences.getInstance();
        if (token != null) {
          await prefs.setString('auth_token', token);
        }
        if (idWarga != null) {
          await prefs.setString('id_warga', idWarga);
        }
        if (userModel.avatarUrl != null && userModel.avatarUrl!.isNotEmpty) {
          await prefs.setString('avatar_url', userModel.avatarUrl!);
        } else {
          await prefs.remove('avatar_url');
        }

        final namaWarga = userModel.profil?.nama ?? userModel.username;
        await prefs.setString('nama_warga', namaWarga.toUpperCase());

        final saldo = userModel.profil?.saldo;
        if (saldo != null) {
          await prefs.setDouble('saldo', saldo);
          await prefs.setDouble('saldo_warga', saldo);
        }

        return {
          'success': true,
          'verified': true,
          'token': token,
          'user': userModel,
          'message': data['message'] ?? 'Email sudah terkonfirmasi.',
        };
      }

      return {
        'success': false,
        'verified': false,
        'message':
            data['message'] ??
            'Email belum dikonfirmasi. Silakan klik link di email Anda.',
      };
    } catch (e) {
      debugPrint('Error Check Verification Exception: $e');
      return {
        'success': false,
        'verified': false,
        'message': 'Koneksi error: $e',
      };
    }
  }

  // 4. KIRIM ULANG LINK KONFIRMASI EMAIL
  Future<Map<String, dynamic>> resendVerificationLink(String email) async {
    try {
      final response = await ApiService.post(
        'email/resend-verification',
        body: jsonEncode({'email': email.trim().toLowerCase()}),
      );

      final data = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200,
        'verified': data['verified'] == true,
        'message':
            data['message'] ??
            (response.statusCode == 200
                ? 'Link konfirmasi baru telah dikirim.'
                : 'Gagal mengirim ulang link konfirmasi.'),
      };
    } catch (e) {
      debugPrint('Error Resend Verification Exception: $e');
      return {'success': false, 'message': 'Koneksi error: $e'};
    }
  }
}
