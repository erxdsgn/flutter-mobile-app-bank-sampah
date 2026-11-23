import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import 'api_service.dart';

class ProductService {
  Future<List<ProductModel>> getKatalogProduk(String token) async {
    final response = await http.get(
      Uri.parse('${ApiService.baseUrl}/produk'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(ApiService.defaultTimeout);

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(response.body);
      final List<dynamic> listData = body['data'] ?? [];
      return listData.map((item) => ProductModel.fromJson(item)).toList();
    } else {
      throw Exception(
        ApiService.extractErrorMessage(
          response,
          'Gagal mengambil data produk: ${response.statusCode}',
        ),
      );
    }
  }
}