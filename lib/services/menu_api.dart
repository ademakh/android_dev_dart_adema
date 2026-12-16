import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/recipe.dart';
import 'local_storage.dart';

class MenuApi {
  static const String baseUrl =
      'https://dummyjson.com/recipes';

  static const int idOffset = 10000;

  static Recipe parseRecipe(Map<String, dynamic> json) {
    final apiId = (json['id'] as num).toInt();

    return Recipe(
      id: idOffset + apiId,
      name: json['name'] as String,
      image: json['image'] as String,
      category: json['cuisine'] as String? ?? 'Блюда',
      rating: (json['rating'] as num).toDouble(),
      price: 1800 + (apiId % 8) * 200,

      ingredients: List<String>.from(
        json['ingredients'] as List,
      ),

      steps: List<String>.from(
        json['instructions'] as List,
      ),
    );
  }

  static List<Recipe> _parse(String body) {
    final data = jsonDecode(body) as Map<String, dynamic>;

    return (data['recipes'] as List<dynamic>)
        .map(
          (item) => parseRecipe(
        item as Map<String, dynamic>,
      ),
    )
        .toList();
  }

  static Future<List<Recipe>> fetchMenu() async {
    final response = await http
        .get(Uri.parse('$baseUrl?limit=30'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Ошибка сервера: ${response.statusCode}',
      );
    }

    final menu = _parse(response.body);

    if (menu.isEmpty) {
      throw Exception('Меню недоступно');
    }

    await LocalStorage.saveMenuCache(response.body);

    return menu;
  }

  static List<Recipe> cached() {
    try {
      final raw = LocalStorage.loadMenuCache();

      return raw == null ? [] : _parse(raw);
    } catch (_) {
      return [];
    }
  }

  static Future<Recipe> fetchRecipe(int id) async {
    if (id <= idOffset) {
      throw ArgumentError('Некорректный ID');
    }

    final response = await http
        .get(Uri.parse('$baseUrl/${id - idOffset}'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Блюдо не найдено');
    }

    return parseRecipe(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}