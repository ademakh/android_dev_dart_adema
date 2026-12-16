import 'recipe.dart';

class CartLine {
  final Recipe recipe;
  final int quantity;

  const CartLine({
    required this.recipe,
    required this.quantity,
  });

  int get subtotal => recipe.price * quantity;

  Map<String, dynamic> toJson() => {
    'recipe': recipe.toJson(),
    'quantity': quantity,
  };

  factory CartLine.fromJson(Map<String, dynamic> json) {
    return CartLine(
      recipe: Recipe.fromJson(
        json['recipe'] as Map<String, dynamic>,
      ),
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}