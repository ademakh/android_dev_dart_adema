import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../services/local_storage.dart';

class CartProvider extends ChangeNotifier {
  final List<Recipe> _items = [];

  CartProvider() {
    _items.addAll(LocalStorage.loadCart());
  }

  List<Recipe> get items => List.unmodifiable(_items);
  int get count => _items.length;
  int get totalPrice => _items.fold(0, (sum, r) => sum + r.price);

  bool contains(Recipe recipe) => _items.any((r) => r.id == recipe.id);

  void _save() => LocalStorage.saveCart(_items);

  void toggle(Recipe recipe) {
    if (contains(recipe)) {
      _items.removeWhere((r) => r.id == recipe.id);
    } else {
      _items.add(recipe);
    }
    _save();
    notifyListeners();
  }

  /// Удалить один товар (кнопка на экране корзины).
  void remove(Recipe recipe) {
    _items.removeWhere((r) => r.id == recipe.id);
    _save();
    notifyListeners();
  }

  /// Кнопка "Clear All".
  void clear() {
    _items.clear();
    _save();
    notifyListeners();
  }
}
