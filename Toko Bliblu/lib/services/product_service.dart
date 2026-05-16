import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductService {
  static const String _baseUrl = 'https://dummyjson.com/products';

  static Future<List<Product>> getProducts({int limit = 30, int skip = 0}) async {
    final res = await http.get(Uri.parse('$_baseUrl?limit=$limit&skip=$skip'));
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final list = data['products'] as List;
      return list.map((p) => Product.fromJson(p)).toList();
    }
    throw Exception('Gagal memuat produk');
  }

  static Future<Product> getProductById(int id) async {
    final res = await http.get(Uri.parse('$_baseUrl/$id'));
    if (res.statusCode == 200) {
      return Product.fromJson(json.decode(res.body));
    }
    throw Exception('Gagal memuat detail produk');
  }

  static Future<List<Product>> searchProducts(String query) async {
    final res = await http.get(Uri.parse('$_baseUrl/search?q=$query'));
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final list = data['products'] as List;
      return list.map((p) => Product.fromJson(p)).toList();
    }
    throw Exception('Gagal mencari produk');
  }
}
