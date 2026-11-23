import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/item_setoran_model.dart';
import '../models/kategori_sampah_model.dart';
import '../models/transaksi_model.dart';
import 'api_service.dart';

class SetoranService {
  static const Duration _timeout = Duration(seconds: 20);

  // ==========================================
  // 1. MENGAMBIL KATEGORI SAMPAH
  // ==========================================
  Future<List<KategoriSampahModel>> getKategori(String token) async {
    final response = await http.get(
      Uri.parse('${ApiService.baseUrl}/kategori-sampah'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    ).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception(
        ApiService.extractErrorMessage(
          response,
          'Gagal memuat kategori sampah.',
        ),
      );
    }

    final dynamic body = jsonDecode(response.body);
    final List<dynamic> data;
    if (body is List) {
      data = body;
    } else if (body is Map && body['data'] is List) {
      data = body['data'];
    } else if (body is Map &&
        body['data'] is Map &&
        body['data']['data'] is List) {
      data = body['data']['data'];
    } else {
      data = [];
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map((e) => KategoriSampahModel.fromJson(e))
        .toList();
  }

  // ==========================================
  // 2. MENGIRIM SETORAN SAMPAH MULTI-ITEM
  //    Return: Map response body (data terbaru dari backend)
  // ==========================================
  Future<Map<String, dynamic>?> submitSetoran({
    required String token,
    required List<ItemSetoranModel> items,
    File? foto,
  }) async {
    if (items.isEmpty) {
      throw Exception('Pilih minimal 1 jenis sampah.');
    }

    // ⚠️ VALIDASI KRITIS: cegah kirim item dengan id_kategori = 0
    // Jika ini lolos, backend bisa terima data invalid dan saldo ter-reset.
    for (final item in items) {
      if (item.kategori.idKategori <= 0) {
        throw Exception(
          'Kategori sampah tidak valid (ID=0). Silakan muat ulang halaman dan pilih ulang kategori.',
        );
      }
      if (item.jumlah <= 0) {
        throw Exception('Jumlah sampah harus lebih dari 0.');
      }
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiService.baseUrl}/setor-sampah'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';

    final itemsJson = jsonEncode(
      items.map((item) => item.toJson()).toList(),
    );
    request.fields['items'] = itemsJson;

    // 🔍 Debug log: pastikan id_kategori benar
    debugPrint('📤 [SETOR] items dikirim: $itemsJson');

    if (foto != null) {
      request.files.add(
        await http.MultipartFile.fromPath('foto_sampah', foto.path),
      );
    }

    final streamedResponse = await request.send().timeout(_timeout);
    final response = await http.Response.fromStream(streamedResponse);

    // 🔍 Debug log: lihat response backend
    debugPrint('📥 [SETOR] status: ${response.statusCode}');
    debugPrint('📥 [SETOR] body: ${response.body}');

    if (response.statusCode == 201 || response.statusCode == 200) {
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic>) return body;
        return null;
      } catch (_) {
        return null;
      }
    }

    throw Exception(
      ApiService.extractErrorMessage(response, 'Gagal mengirim setoran.'),
    );
  }

  // ==========================================
  // 3. MENGAMBIL RIWAYAT TRANSAKSI
  // ==========================================
  Future<List<TransaksiModel>> getHistory(String token) async {
    final response = await http.get(
      Uri.parse('${ApiService.baseUrl}/riwayat-setoran'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    ).timeout(_timeout);

    if (response.statusCode == 200) {
      final dynamic body = jsonDecode(response.body);

      final List<dynamic> data = body is List
          ? body
          : (body['data'] is List ? body['data'] : []);

      return data.map((item) => TransaksiModel.fromJson(item)).toList();
    } else {
      throw Exception(
        ApiService.extractErrorMessage(
          response,
          'Gagal memuat riwayat transaksi.',
        ),
      );
    }
  }
}