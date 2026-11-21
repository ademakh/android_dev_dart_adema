import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_data.dart';
import '../providers/cart_provider.dart';

/// Карточка рецепта для режима Grid (2 колонки, childAspectRatio: 0.72).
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
    final badge = _badgeFor(recipe);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  recipe.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return const Center(
                      child: Icon(Icons.restaurant, size: 50),
                    );
                  },
                ),

                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(onTap: onTap),
                  ),
                ),

                if (badge != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badge.color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // Кнопка избранного
                Positioned(
                  top: 8,
                  right: 8,
                  child: AnimatedBuilder(
                    animation: appData,
                    builder: (context, child) {
                      final liked = appData.isFavorite(recipe);

                      return Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: liked
                              ? 'Убрать из избранного'
                              : 'В избранное',
                          onPressed: () => appData.toggleFavorite(recipe),
                          icon: Icon(
                            liked ? Icons.favorite : Icons.favorite_border,
                            color: Colors.deepOrange,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Кнопка корзины (Provider)
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Consumer<CartProvider>(
                    builder: (context, cart, child) {
                      final inCart = cart.contains(recipe);

                      return Material(
                        color: inCart ? Colors.green : Colors.white,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip:
                          inCart ? 'Убрать из корзины' : 'В корзину',
                          onPressed: () => cart.toggle(recipe),
                          icon: Icon(
                            inCart
                                ? Icons.shopping_cart
                                : Icons.add_shopping_cart_outlined,
                            color: inCart ? Colors.white : Colors.deepOrange,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          InkWell(
            onTap: onTap,
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(10),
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
                    Text(
                      '${recipe.category} • ⭐ ${recipe.rating}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${recipe.price} ₸',
                      style: const TextStyle(
                        color: Colors.deepOrange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Данные бейджа: текст и цвет.
class _BadgeData {
  final String label;
  final Color color;
  const _BadgeData(this.label, this.color);
}

/// Какой бейдж показать на карточке (или null, если бейдж не нужен).
_BadgeData? _badgeFor(Recipe recipe) {
  if (recipe.id >= 100) return const _BadgeData('Новинка', Colors.green);
  if (recipe.rating >= 4.8) return const _BadgeData('Хит', Colors.deepOrange);
  if (recipe.price <= 1200) return const _BadgeData('Выгодно', Colors.blue);
  return null;
}