import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'local_storage.dart';

/// Тип ошибки: по нему экран выбирает иконку.
enum ApiErrorType { network, client, server, unknown }

/// Ошибка с понятным текстом для экрана.
class ApiException implements Exception {
  final String message;
  final ApiErrorType type;
  ApiException(this.message, {this.type = ApiErrorType.unknown});

  @override
  String toString() => message;
}

class ProductApi {
  static const String _url = 'https://fakestoreapi.com/products';

  static List<Product> _parse(String body) {
    final data = jsonDecode(body) as List<dynamic>;
    return data
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Берёт данные из сети. При успехе кладёт ответ в кэш на диск.
  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await http
          .get(Uri.parse(_url))
          .timeout(const Duration(seconds: 10));

      final code = response.statusCode;

      if (code == 200) {
        final products = _parse(response.body);
        await LocalStorage.saveProductsCache(response.body);
        return products;
      }
      if (code == 404) {
        throw ApiException(
          'Данные не найдены (404)',
          type: ApiErrorType.client,
        );
      }
      if (code >= 500) {
        throw ApiException(
          'Ошибка сервера ($code). Попробуйте позже',
          type: ApiErrorType.server,
        );
      }
      if (code >= 400) {
        throw ApiException(
          'Ошибка запроса ($code)',
          type: ApiErrorType.client,
        );
      }
      throw ApiException('Неожиданный ответ сервера ($code)');
    } on TimeoutException {
      throw ApiException(
        'Сервер не ответил за 10 секунд',
        type: ApiErrorType.network,
      );
    } on SocketException {
      throw ApiException(
        'Нет подключения к интернету',
        type: ApiErrorType.network,
      );
    } on http.ClientException {
      throw ApiException(
        'Нет подключения к интернету',
        type: ApiErrorType.network,
      );
    } on FormatException {
      throw ApiException(
        'Сервер вернул некорректные данные',
        type: ApiErrorType.server,
      );
    } on TypeError {
      throw ApiException(
        'Сервер вернул данные в неожиданном формате',
        type: ApiErrorType.server,
      );
    }
  }

  /// Офлайн: товары из последнего успешного ответа (или пустой список).
  static List<Product> loadCached() {
    final raw = LocalStorage.loadProductsCache();
    if (raw == null) return [];
    try {
      return _parse(raw);
    } catch (_) {
      return [];
    }
  }
}
