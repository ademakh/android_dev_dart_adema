import 'package:flutter/material.dart';
import '../app_data.dart';
import 'cart_page.dart';

class RecipeDetailPage extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailPage({
    super.key,
    required this.recipe,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Рецепт'),
        actions: [
          AnimatedBuilder(
            animation: appData,
            builder: (context, child) {
              final liked = appData.isFavorite(recipe);

              return IconButton(
                tooltip: liked
                    ? 'Убрать из избранного'
                    : 'Добавить в избранное',
                icon: Icon(
                  liked ? Icons.favorite : Icons.favorite_border,
                  color: liked ? Colors.deepOrange : null,
                ),
                onPressed: () {
                  appData.toggleFavorite(recipe);
                },
              );
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Image.network(
              recipe.image,
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return const SizedBox(
                  height: 250,
                  child: Center(
                    child: Icon(Icons.restaurant, size: 70),
                  ),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(Icons.star, color: Colors.amber),
                        label: Text('${recipe.rating}'),
                      ),
                      Chip(
                        avatar: const Icon(Icons.restaurant_menu),
                        label: Text(recipe.category),
                      ),
                      Chip(
                        avatar: const Icon(Icons.payments_outlined),
                        label: Text('${recipe.price} ₸'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Ингредиенты',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...recipe.ingredients.map(
                        (ingredient) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: Colors.deepOrange,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ingredient,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Как приготовить',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...recipe.steps.asMap().entries.map(
                        (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.deepOrange,
                            child: Text(
                              '${entry.key + 1}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Кнопка остаётся внизу страницы при прокрутке.
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Row(
          children: [
            AnimatedBuilder(
              animation: appData,
              builder: (context, child) {
                final liked = appData.isFavorite(recipe);

                return IconButton(
                  tooltip: liked
                      ? 'Убрать из избранного'
                      : 'Добавить в избранное',
                  iconSize: 30,
                  onPressed: () {
                    appData.toggleFavorite(recipe);
                  },
                  icon: Icon(
                    liked ? Icons.favorite : Icons.favorite_border,
                    color: liked ? Colors.deepOrange : null,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    appData.addToCart(recipe);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${recipe.name} добавлено в корзину',
                        ),
                        action: SnackBarAction(
                          label: 'Корзина',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CartPage(),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: const Text('Добавить в корзину'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}