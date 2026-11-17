import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../models/product.dart';

/// Ошибка с понятным текстом для экрана.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ProductApi {
  static const String _url = 'https://fakestoreapi.com/products';

  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 10));

      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(response.body) as List<dynamic>;
          return data
              .map((item) => Product.fromJson(item as Map<String, dynamic>))
              .toList();
        case 404:
          throw ApiException('Данные не найдены (404)');
        case 500:
          throw ApiException('Ошибка сервера (500)');
        default:
          throw ApiException('Ошибка запроса: код ${response.statusCode}');
      }
    } on TimeoutException {
      throw ApiException('Сервер не ответил за 10 секунд');
    } on SocketException {
      throw ApiException('Нет подключения к интернету');
    } on FormatException {
      throw ApiException('Сервер вернул некорректные данные');
    }
  }
}