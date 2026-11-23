import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class ForgotPasswordService {
  /// Helper untuk mengekstrak field `message` dari body JSON dengan aman.
  /// Mengembalikan [fallback] jika body kosong, bukan JSON, atau tidak
  /// memiliki field `message` bertipe String.
  static String _extractMessage(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } catch (_) {
      // Body bukan JSON — abaikan dan pakai fallback.
    }
    return fallback;
  }

  /// Helper terpusat untuk semua request POST di service ini.
  static Future<Map<String, dynamic>> _post({
    required String path,
    required Map<String, dynamic> body,
    required String successFallback,
    required String errorFallback,
    Set<int> successCodes = const {200, 201},
  }) async {
    final response = await ApiService.post(
      path,
      body: jsonEncode(body),
    );

    final isSuccess = successCodes.contains(response.statusCode);
    return {
      'statusCode': response.statusCode,
      'message': isSuccess
          ? _extractMessage(response, successFallback)
          : ApiService.extractErrorMessage(response, errorFallback),
    };
  }

  static Future<Map<String, dynamic>> sendOtp(String email) {
    return _post(
      path: '/forgot-password',
      body: {'email': email},
      successFallback: 'Kode OTP terkirim.',
      errorFallback: 'Gagal mengirim kode OTP.',
    );
  }

  static Future<Map<String, dynamic>> verifyOtp(String email, String otp) {
    return _post(
      path: '/verify-otp',
      body: {'email': email, 'otp': otp},
      successFallback: 'Kode OTP valid.',
      errorFallback: 'Kode OTP salah atau kedaluwarsa.',
    );
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String passwordConfirmation,
  }) {
    return _post(
      path: '/reset-password',
      body: {
        'email': email,
        'otp': otp,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      successFallback: 'Password berhasil diperbarui.',
      errorFallback: 'Gagal mengubah password.',
    );
  }
}