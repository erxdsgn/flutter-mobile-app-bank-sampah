import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/trash_price_model.dart';
import 'api_service.dart';

class TrashService {
  Future<List<TrashPrice>> getHargaSampah({String? search}) async {
    try {
      Uri uri = Uri.parse('${ApiService.baseUrl}/harga-sampah');
      if (search != null && search.trim().isNotEmpty) {
        uri = uri.replace(queryParameters: {'search': search.trim()});
      }

      final response = await http
          .get(uri, headers: ApiService.headers)
          .timeout(ApiService.defaultTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        final List data = body['data'] ?? [];
        return data.map((json) => TrashPrice.fromJson(json)).toList();
      } else {
        throw Exception('Gagal memuat data harga sampah dari server.');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}