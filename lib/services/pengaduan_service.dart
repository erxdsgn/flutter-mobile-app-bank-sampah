import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/pengaduan_model.dart';
import 'api_service.dart';

class PengaduanService {
  final String baseUrl;
  final String token;

  PengaduanService({
    String? baseUrl,
    required this.token,
  }) : baseUrl = (baseUrl != null && baseUrl.trim().isNotEmpty)
            ? baseUrl.trim()
            : ApiService.baseUrl;

  Uri _uri(String path) {
    final cleanBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final cleanPath = path.replaceFirst(RegExp(r'^/+'), '');
    return Uri.parse('$cleanBase/$cleanPath');
  }

  Map<String, String> get _authHeaders => {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  Map<String, dynamic> _decodeJsonObject(String rawBody) {
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<List<PengaduanModel>> fetchPengaduan() async {
    try {
      final res = await http
          .get(_uri('pengaduan'), headers: _authHeaders)
          .timeout(ApiService.defaultTimeout);

      final body = _decodeJsonObject(res.body);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception(
          ApiService.extractErrorMessage(
            res,
            body['message']?.toString() ?? 'Gagal memuat daftar pengaduan.',
          ),
        );
      }

      final rawData = body['data'];
      final List<dynamic> list = rawData is List
          ? rawData
          : (jsonDecode(res.body) is List
              ? jsonDecode(res.body) as List
              : const []);

      return list
          .whereType()
          .map((item) => PengaduanModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on TimeoutException {
      throw Exception('Koneksi gagal. Periksa jaringan internet Anda.');
    } on SocketException {
      throw Exception('Koneksi gagal. Periksa jaringan internet Anda.');
    }
  }

  Future<PengaduanModel> kirimPengaduan({
    required String kategori,
    required String judul,
    required String deskripsi,
    File? fotoBukti,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _uri('pengaduan'))
        ..headers.addAll(_authHeaders)
        ..fields['kategori'] = kategori.trim()
        ..fields['judul'] = judul.trim()
        ..fields['deskripsi'] = deskripsi.trim();

      if (fotoBukti != null) {
        request.files.add(
          await http.MultipartFile.fromPath('foto', fotoBukti.path),
        );
      }

      final streamedResponse =
          await request.send().timeout(ApiService.defaultTimeout);
      final responseBody = await streamedResponse.stream.bytesToString();
      final decoded = _decodeJsonObject(responseBody);

      if (streamedResponse.statusCode < 200 ||
          streamedResponse.statusCode >= 300) {
        final syntheticResponse = http.Response(
          responseBody,
          streamedResponse.statusCode,
        );
        throw Exception(
          ApiService.extractErrorMessage(
            syntheticResponse,
            decoded['message']?.toString() ?? 'Gagal mengirim pengaduan.',
          ),
        );
      }

      final rawData = decoded['data'];
      final dataMap = rawData is Map
          ? Map<String, dynamic>.from(rawData)
          : decoded;
      return PengaduanModel.fromJson(dataMap);
    } on TimeoutException {
      throw Exception('Koneksi gagal. Periksa jaringan internet Anda.');
    } on SocketException {
      throw Exception('Koneksi gagal. Periksa jaringan internet Anda.');
    }
  }
}