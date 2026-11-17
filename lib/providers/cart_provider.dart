import 'package:flutter/foundation.dart';
import '../models/recipe.dart';

class CartProvider extends ChangeNotifier {
  final List<Recipe> _items = [];

  List<Recipe> get items => List.unmodifiable(_items);
  int get count => _items.length;
  int get totalPrice => _items.fold(0, (sum, r) => sum + r.price);

  bool contains(Recipe recipe) => _items.any((r) => r.id == recipe.id);

  /// Переключатель "Add to Cart": нет в корзине -> добавить, есть -> убрать.
  void toggle(Recipe recipe) {
    if (contains(recipe)) {
      _items.removeWhere((r) => r.id == recipe.id);
    } else {
      _items.add(recipe);
    }
    notifyListeners();
  }

  /// Удалить один товар (кнопка на экране корзины).
  void remove(Recipe recipe) {
    _items.removeWhere((r) => r.id == recipe.id);
    notifyListeners();
  }

  /// Кнопка "Clear All".
  void clear() {
    _items.clear();
    notifyListeners();
  }
}