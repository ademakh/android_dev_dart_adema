import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_data.dart';
import '../providers/cart_provider.dart';

class RecipeListItem extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const RecipeListItem({
    super.key,
    required this.recipe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final quantity =
    context.watch<CartProvider>().quantityOf(recipe);

    return ListTile(
      onTap: onTap,

      leading: Hero(
        tag: 'recipe_image_${recipe.id}',

        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),

          child: Image.network(
            recipe.image,
            width: 55,
            height: 55,

            fit: BoxFit.cover,

            errorBuilder: (_, __, ___) =>
            const SizedBox(
              width: 55,
              height: 55,
              child: Icon(Icons.restaurant),
            ),
          ),
        ),
      ),

      title: Text(
        recipe.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),

      subtitle: Text(
        '${recipe.price} ₸ • ★ ${recipe.rating}',
      ),

      trailing: IconButton(
        tooltip: 'Добавить порцию',

        icon: Badge(
          isLabelVisible: quantity > 0,

          label: Text('$quantity'),

          child: const Icon(
            Icons.add_shopping_cart_outlined,
          ),
        ),

        onPressed: () {
          context.read<CartProvider>().add(recipe);
        },
      ),
    );
  }
}