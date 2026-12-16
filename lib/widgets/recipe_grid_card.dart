import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_data.dart';
import '../providers/cart_provider.dart';

class RecipeGridCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const RecipeGridCard({
    super.key,
    required this.recipe,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    final quantity = cart.quantityOf(recipe);

    return Card(
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,

                children: [
                  Hero(
                    tag: 'recipe_image_${recipe.id}',

                    child: Image.network(
                      recipe.image,
                      fit: BoxFit.cover,

                      errorBuilder: (_, __, ___) =>
                      const Center(
                        child: Icon(
                          Icons.restaurant,
                          size: 50,
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    top: 8,
                    right: 8,

                    child: AnimatedBuilder(
                      animation: appData,

                      builder: (context, child) {
                        final liked =
                        appData.isFavorite(recipe);

                        return Material(
                          color: Colors.white,
                          shape: const CircleBorder(),

                          child: IconButton(
                            icon: Icon(
                              liked
                                  ? Icons.favorite
                                  : Icons.favorite_border,

                              color: Colors.red,
                            ),

                            onPressed: () {
                              appData.toggleFavorite(recipe);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  Text(
                    recipe.name,

                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    '${recipe.category} • ★ ${recipe.rating}',

                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${recipe.price} ₸',

                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .primary,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      IconButton(
                        tooltip: 'Добавить порцию',

                        icon: Badge(
                          isLabelVisible: quantity > 0,

                          label: Text('$quantity'),

                          child: const Icon(
                            Icons.add_shopping_cart,
                          ),
                        ),

                        onPressed: () {
                          context
                              .read<CartProvider>()
                              .add(recipe);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}