import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // GANTI DENGAN URL PRODUKSI ANDA (WAJIB HTTPS)
  // Contoh: 'https://api.banksampahgemi.com/api'
  static const String baseUrl = 'http://localhost:8000/api'; // Ubah ini saat rilis
  static const Duration defaultTimeout = Duration(seconds: 20);

  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Future<Map<String, String>> headersAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Uri _buildUri(String endpoint) {
    final cleanEndpoint = endpoint.replaceFirst(RegExp(r'^/+'), '');
    return Uri.parse('$baseUrl/$cleanEndpoint');
  }

  // GET Request
  static Future<http.Response> get(String endpoint) async {
    final authHeaders = await headersAuth();
    try {
      return await http
          .get(_buildUri(endpoint), headers: authHeaders)
          .timeout(defaultTimeout);
    } catch (e) {
      throw Exception('Koneksi gagal. Periksa jaringan internet Anda.');
    }
  }

  // POST Request
  static Future<http.Response> post(String endpoint, {String? body}) async {
    final authHeaders = await headersAuth();
    try {
      return await http
          .post(_buildUri(endpoint), headers: authHeaders, body: body)
          .timeout(defaultTimeout);
    } catch (e) {
      throw Exception('Koneksi gagal. Periksa jaringan internet Anda.');
    }
  }

  // PUT Request
  static Future<http.Response> put(String endpoint, {String? body}) async {
    final authHeaders = await headersAuth();
    try {
      return await http
          .put(_buildUri(endpoint), headers: authHeaders, body: body)
          .timeout(defaultTimeout);
    } catch (e) {
      throw Exception('Koneksi gagal. Periksa jaringan internet Anda.');
    }
  }

  // DELETE Request
  static Future<http.Response> delete(String endpoint) async {
    final authHeaders = await headersAuth();
    try {
      return await http
          .delete(_buildUri(endpoint), headers: authHeaders)
          .timeout(defaultTimeout);
    } catch (e) {
      throw Exception('Koneksi gagal. Periksa jaringan internet Anda.');
    }
  }

  // Ekstrak pesan error validasi atau autentikasi dari respon Laravel
  static String extractErrorMessage(http.Response response, String fallback) {
    if (response.statusCode == 401) {
      return 'Sesi berakhir, silakan login ulang.';
    }
    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        final errors = body['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) return first.first.toString();
          return first.toString();
        }
        final message = body['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } catch (_) {}
    return fallback;
  }

  // Menyamakan host, port, dan path relatif gambar dengan baseUrl aktif
  static String fixImageUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';

    final baseUri = Uri.parse(baseUrl);
    final targetOrigin = '${baseUri.scheme}://${baseUri.authority}';

    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      final cleanPath = trimmed.replaceFirst(RegExp(r'^/+'), '');
      return '$targetOrigin/$cleanPath';
    }

    final rawUri = Uri.tryParse(trimmed);
    if (rawUri == null) return trimmed;

    const localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
    if (localHosts.contains(rawUri.host)) {
      final rawOrigin = '${rawUri.scheme}://${rawUri.authority}';
      return trimmed.replaceFirst(rawOrigin, targetOrigin);
    }

    return trimmed;
  }
}