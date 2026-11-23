import 'dart:convert';
import '../models/jadwal_setoran_model.dart';
import 'api_service.dart';

class JadwalSetoranService {
  Future<List<JadwalSetoran>> getJadwalSetoran() async {
    try {
      final response = await ApiService.get('jadwal-setoran');

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);

        if (body['success'] == true && body['data'] != null) {
          final List<dynamic> listData = body['data'];
          return listData
              .map((item) => JadwalSetoran.fromJson(item))
              .toList();
        }
        return [];
      } else {
        throw Exception(
          ApiService.extractErrorMessage(
            response,
            'Gagal memuat jadwal. Kode: ${response.statusCode}',
          ),
        );
      }
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }
}