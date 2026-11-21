import 'package:flutter/material.dart';
import '../app_data.dart';
import 'recipe_detail_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Избранное'),
      ),
      body: AnimatedBuilder(
        animation: appData,
        builder: (context, child) {
          final favoriteRecipes = appData.allRecipes
              .where((recipe) => appData.isFavorite(recipe))
              .toList();

          if (favoriteRecipes.isEmpty) {
            return const Center(
              child: Text('В избранном пока нет рецептов'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: favoriteRecipes.length,
            itemBuilder: (context, index) {
              final recipe = favoriteRecipes[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  // Нажатие на карточку открывает страницу рецепта
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RecipeDetailPage(recipe: recipe),
                      ),
                    );
                  },
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      recipe.image,
                      width: 65,
                      height: 65,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const Icon(Icons.restaurant),
                    ),
                  ),
                  title: Text(recipe.name),
                  subtitle: Text('${recipe.price} ₸'),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.favorite,
                      color: Colors.deepOrange,
                    ),
                    onPressed: () {
                      appData.toggleFavorite(recipe);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}