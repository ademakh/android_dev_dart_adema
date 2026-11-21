import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_data.dart';
import '../providers/cart_provider.dart';

/// Строка рецепта для режима List Feed:
/// аватар, название, тег категории, рейтинг, цена, избранное и корзина.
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
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  recipe.image,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.restaurant),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              recipe.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.star, size: 16, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text('${recipe.rating}'),
                      ],
                    ),
                  ],
                ),
              ),

              Text(
                '${recipe.price} ₸',
                style: const TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Избранное
              AnimatedBuilder(
                animation: appData,
                builder: (context, child) {
                  final liked = appData.isFavorite(recipe);

                  return IconButton(
                    tooltip: liked ? 'Убрать из избранного' : 'В избранное',
                    onPressed: () => appData.toggleFavorite(recipe),
                    icon: Icon(
                      liked ? Icons.favorite : Icons.favorite_border,
                      color: Colors.deepOrange,
                    ),
                  );
                },
              ),

              // Корзина (Provider): добавить / убрать
              Consumer<CartProvider>(
                builder: (context, cart, child) {
                  final inCart = cart.contains(recipe);

                  return IconButton(
                    tooltip: inCart ? 'Убрать из корзины' : 'В корзину',
                    onPressed: () => cart.toggle(recipe),
                    icon: Icon(
                      inCart
                          ? Icons.shopping_cart
                          : Icons.add_shopping_cart_outlined,
                      color: inCart ? Colors.green : Colors.deepOrange,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}