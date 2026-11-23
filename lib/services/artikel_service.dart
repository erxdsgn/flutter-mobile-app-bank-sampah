import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/artikel_model.dart';
import 'api_service.dart';

class ArtikelService {
  Future<List<ItemDataModel>> fetchArtikel({String? jenis}) async {
    Uri uri = Uri.parse('${ApiService.baseUrl}/artikel-edukasi');

    if (jenis != null && jenis.isNotEmpty && jenis != 'All') {
      String queryJenis = jenis.toLowerCase();
      if (jenis == 'Event') {
        queryJenis = 'event';
      }
      uri = uri.replace(queryParameters: {'jenis': queryJenis});
    }

    try {
      final response = await http
          .get(uri, headers: ApiService.headers)
          .timeout(ApiService.defaultTimeout);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final List data = jsonResponse['data'] ?? [];
        return data.map((item) => ItemDataModel.fromJson(item)).toList();
      } else {
        throw Exception('Server merespons dengan kode: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal terhubung ke server: $e');
    }
  }
}