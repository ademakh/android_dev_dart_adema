import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../models/cart_line.dart';
import '../models/order.dart';
import '../services/local_storage.dart';

class CartProvider extends ChangeNotifier {
  List<CartLine> _lines = [];
  List<FoodOrder> _orders = [];

  bool _placing = false;
  Future<void> _pending = Future<void>.value();

  CartProvider() {
    final data = LocalStorage.loadDelivery();

    try {
      if (data != null) {
        _lines = (data['cart'] as List<dynamic>)
            .map((item) => CartLine.fromJson(
          item as Map<String, dynamic>,
        ))
            .toList();

        _orders = (data['orders'] as List<dynamic>)
            .map((item) => FoodOrder.fromJson(
          item as Map<String, dynamic>,
        ))
            .toList();
      } else {
        _lines = LocalStorage.loadCart()
            .map((recipe) => CartLine(
          recipe: recipe,
          quantity: 1,
        ))
            .toList();
      }
    } catch (_) {
      _lines = [];
      _orders = [];
    }
  }

  List<CartLine> get lines => List.unmodifiable(_lines);

  List<FoodOrder> get orders =>
      List.unmodifiable(_orders);

  List<Recipe> get items =>
      _lines.map((line) => line.recipe).toList();

  bool get placing => _placing;

  int get count =>
      _lines.fold(0, (sum, line) => sum + line.quantity);

  int get totalPrice =>
      _lines.fold(0, (sum, line) => sum + line.subtotal);

  int quantityOf(Recipe recipe) {
    for (final line in _lines) {
      if (line.recipe.id == recipe.id) {
        return line.quantity;
      }
    }

    return 0;
  }

  bool contains(Recipe recipe) => quantityOf(recipe) > 0;

  Map<String, dynamic> _snapshot(
      List<CartLine> lines,
      List<FoodOrder> orders,
      ) {
    return {
      'cart': lines.map((item) => item.toJson()).toList(),
      'orders': orders.map((item) => item.toJson()).toList(),
    };
  }

  Future<void> _persist(Map<String, dynamic> data) {
    final next = _pending.then(
          (_) => LocalStorage.saveDelivery(data),
    );

    _pending = next.catchError((Object error) {
      debugPrint('Storage error: $error');
    });

    return next;
  }

  void _changed() {
    notifyListeners();

    _persist(
      _snapshot(_lines, _orders),
    ).catchError((Object _) {});
  }

  void setQuantity(Recipe recipe, int quantity) {
    if (_placing) return;

    final value = quantity.clamp(0, 99).toInt();

    final index = _lines.indexWhere(
          (item) => item.recipe.id == recipe.id,
    );

    if (index == -1) {
      if (value > 0) {
        _lines.add(CartLine(
          recipe: recipe,
          quantity: value,
        ));
      }
    } else if (value == 0) {
      _lines.removeAt(index);
    } else {
      _lines[index] = CartLine(
        recipe: recipe,
        quantity: value,
      );
    }

    _changed();
  }

  void add(Recipe recipe) {
    setQuantity(recipe, quantityOf(recipe) + 1);
  }

  void remove(Recipe recipe) {
    setQuantity(recipe, 0);
  }

  void toggle(Recipe recipe) {
    if (contains(recipe)) {
      remove(recipe);
    } else {
      add(recipe);
    }
  }

  void clear() {
    if (_placing) return;

    _lines.clear();
    _changed();
  }

  Future<FoodOrder> placeOrder({
    required DeliveryMethod method,
    required String address,
    required String phone,
    required String comment,
  }) async {
    if (_placing || _lines.isEmpty) {
      throw StateError('Корзина недоступна');
    }

    if (address.trim().isEmpty || phone.trim().isEmpty) {
      throw ArgumentError('Заполните данные доставки');
    }

    _placing = true;
    notifyListeners();

    final now = DateTime.now();

    final order = FoodOrder(
      id: now.microsecondsSinceEpoch.toString(),
      createdAt: now,
      lines: _lines,
      method: method,
      address: address.trim(),
      phone: phone.trim(),
      comment: comment.trim(),
      deliveryFee: FoodOrder.feeFor(
        method,
        totalPrice,
      ),
    );

    final updatedOrders = [order, ..._orders];

    try {
      await _persist(
        _snapshot([], updatedOrders),
      );

      _lines = [];
      _orders = updatedOrders;

      return order;
    } finally {
      _placing = false;
      notifyListeners();
    }
  }

  Future<void> flush() => _pending;
}