import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_data.dart';
import '../providers/cart_provider.dart';

import 'cart_page.dart';

class RecipeDetailPage extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailPage({
    super.key,
    required this.recipe,
  });

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    final quantity = cart.quantityOf(recipe);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Блюдо'),

        actions: [
          AnimatedBuilder(
            animation: appData,

            builder: (context, child) {
              final liked = appData.isFavorite(recipe);

              return IconButton(
                icon: Icon(
                  liked
                      ? Icons.favorite
                      : Icons.favorite_border,

                  color: liked ? Colors.red : null,
                ),

                onPressed: () {
                  appData.toggleFavorite(recipe);
                },
              );
            },
          ),

          IconButton(
            tooltip: 'Корзина',

            icon: Badge(
              isLabelVisible: cart.count > 0,

              label: Text('${cart.count}'),

              child: const Icon(
                Icons.shopping_bag_outlined,
              ),
            ),

            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CartPage(),
                ),
              );
            },
          ),
        ],
      ),

      body: ListView(
        children: [
          Hero(
            tag: 'recipe_image_${recipe.id}',

            child: Image.network(
              recipe.image,
              height: 280,
              width: double.infinity,
              fit: BoxFit.cover,

              errorBuilder: (_, __, ___) =>
              const SizedBox(
                height: 280,
                child: Icon(
                  Icons.restaurant,
                  size: 80,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  recipe.name,

                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,

                  children: [
                    Chip(
                      avatar: const Icon(
                        Icons.star,
                        color: Colors.amber,
                      ),

                      label: Text('${recipe.rating}'),
                    ),

                    Chip(
                      label: Text(recipe.category),
                    ),

                    Chip(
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

                for (final ingredient in recipe.ingredients)
                  ListTile(
                    contentPadding: EdgeInsets.zero,

                    leading: const Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                    ),

                    title: Text(ingredient),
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

                for (
                var i = 0;
                i < recipe.steps.length;
                i++
                )
                  Padding(
                    padding:
                    const EdgeInsets.only(bottom: 16),

                    child: Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [
                        CircleAvatar(
                          radius: 16,
                          child: Text('${i + 1}'),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            recipe.steps[i],

                            style: const TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),

        child: FilledButton.icon(
          icon: const Icon(
            Icons.add_shopping_cart,
          ),

          label: Text(
            quantity == 0
                ? 'Добавить — ${recipe.price} ₸'
                : 'Добавить ещё ($quantity в корзине)',
          ),

          onPressed: () {
            context.read<CartProvider>().add(recipe);
          },
        ),
      ),
    );
  }
}