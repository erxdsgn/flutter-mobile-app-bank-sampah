import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Gunakan 'http://localhost:8000/api' untuk HP fisik (kabel data + adb reverse)
  // Gunakan 'http://10.0.2.2:8000/api' untuk Android Emulator
  static const String baseUrl = 'http://localhost:8000/api';
  static const Duration defaultTimeout = Duration(seconds: 15);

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
    return await http
        .get(_buildUri(endpoint), headers: authHeaders)
        .timeout(defaultTimeout);
  }

  // POST Request
  static Future<http.Response> post(
    String endpoint, {
    String? body,
  }) async {
    final authHeaders = await headersAuth();
    return await http
        .post(_buildUri(endpoint), headers: authHeaders, body: body)
        .timeout(defaultTimeout);
  }

  // PUT Request
  static Future<http.Response> put(
    String endpoint, {
    String? body,
  }) async {
    final authHeaders = await headersAuth();
    return await http
        .put(_buildUri(endpoint), headers: authHeaders, body: body)
        .timeout(defaultTimeout);
  }

  // DELETE Request
  static Future<http.Response> delete(String endpoint) async {
    final authHeaders = await headersAuth();
    return await http
        .delete(_buildUri(endpoint), headers: authHeaders)
        .timeout(defaultTimeout);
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

    // Jika backend mengirim path relatif (mis. "/storage/produk/foto.jpg")
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      final cleanPath = trimmed.replaceFirst(RegExp(r'^/+'), '');
      return '$targetOrigin/$cleanPath';
    }

    final rawUri = Uri.tryParse(trimmed);
    if (rawUri == null) return trimmed;

    // Samakan host & port lokal (localhost / 127.0.0.1 / 10.0.2.2) dengan baseUrl
    const localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
    if (localHosts.contains(rawUri.host)) {
      final rawOrigin = '${rawUri.scheme}://${rawUri.authority}';
      return trimmed.replaceFirst(rawOrigin, targetOrigin);
    }

    return trimmed;
  }
}