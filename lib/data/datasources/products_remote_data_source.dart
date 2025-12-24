import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/entities/product.dart';
import '../dtos/product_dto.dart';
import 'api_exception.dart';

class ProductsRemoteDataSource {
  ProductsRemoteDataSource({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Product>> fetchProducts() async {
    final uri = Uri.parse('https://fakestoreapi.com/products');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw ApiException('Erro ao carregar produtos (${response.statusCode}).');
    }

    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((json) => ProductDto.fromJson(json as Map<String, dynamic>))
        .map((dto) => dto.toDomain())
        .toList();
  }
}
