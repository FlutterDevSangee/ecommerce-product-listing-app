import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  static const String baseUrl =
      'https://fakestoreapi.com/products';
  static Future<List<ProductModel>>
      fetchProducts() async {
    try {
      final response =
          await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final List data =
            jsonDecode(response.body);
        return data
            .map(
              (e) => ProductModel.fromJson(e),
            )
            .toList();
      } else {
        throw Exception(
          'Failed to load products',
        );
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}