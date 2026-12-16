import 'photo_diary_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_data.dart';
import '../providers/cart_provider.dart';
import 'cart_page.dart';
import 'favorites_page.dart';
import 'product_list_screen.dart';
import 'recipe_detail_page.dart';
import '../widgets/app_drawer.dart';
import '../widgets/empty_state.dart';
import '../widgets/notes_view.dart';
import '../widgets/recipe_grid_card.dart';
import '../widgets/recipe_list_item.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String search = '';
  int currentTab = 0; // 0 = List Feed, 1 = Grid Catalog, 2 = Notes
  bool get isGridView => currentTab == 1;
  bool get isNotesTab => currentTab == 2;

  void openRecipe(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeDetailPage(recipe: recipe),
      ),
    );
  }

  // ---------- Pull-to-Refresh ----------
  Future<void> _onRefresh() async {
    // Имитация запроса в сеть: 1.5 секунды
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    setState(() {
      appData.addNewRecipeToTop(); // новый рецепт попадает на index 0
    });
  }

  // ---------- Swipe-to-Delete + UNDO ----------
  void _deleteRecipe(Recipe recipe) {
    late int removedIndex;

    setState(() {
      removedIndex = appData.removeFromCatalog(recipe);
    });

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('«${recipe.name}» удалён'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              // Возвращаем рецепт на исходный индекс
              appData.restoreToCatalog(recipe, removedIndex);
              if (mounted) {
                setState(() {});
              }
            },
          ),
        ),
      );
  }

  Widget _dismissible(Recipe recipe, Widget child) {
    return Dismissible(
      key: ValueKey(recipe.id), // обязательный уникальный ключ
      direction: DismissDirection.endToStart, // справа налево
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => _deleteRecipe(recipe),
      child: child,
    );
  }

  // ---------- Empty State ----------
  void _resetCatalog() {
    setState(appData.resetCatalog);
  }

  // ---------- List Feed ----------
  Widget _buildList(List<Recipe> items) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(), // refresh работает всегда
      itemCount: items.length,
      separatorBuilder: (context, index) =>
      const Divider(height: 1, thickness: 0.5),
      itemBuilder: (context, index) {
        final recipe = items[index];

        return _dismissible(
          recipe,
          RecipeListItem(
            recipe: recipe,
            onTap: () => openRecipe(recipe),
          ),
        );
      },
    );
  }

  // ---------- Grid Catalog ----------
  Widget _buildGrid(List<Recipe> items) {
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final recipe = items[index];

        return _dismissible(
          recipe,
          RecipeGridCard(
            recipe: recipe,
            onTap: () => openRecipe(recipe),
          ),
        );
      },
    );
  }

  Widget _buildContent(List<Recipe> filteredRecipes) {
    if (appData.catalog.isEmpty) {
      return EmptyState(onReset: _resetCatalog);
    }

    if (filteredRecipes.isEmpty) {
      return const Center(
        child: Text('Рецепты не найдены'),
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: isGridView
          ? _buildGrid(filteredRecipes)
          : _buildList(filteredRecipes),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredRecipes = appData.catalog.where((recipe) {
      final query = search.toLowerCase();

      return recipe.name.toLowerCase().contains(query) ||
          recipe.category.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      drawer: const AppDrawer(), // профиль и тёмная тема
      appBar: AppBar(
        title: Text(
          isNotesTab ? 'Заметки' : 'Мои рецепты',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Лаб 13: Photo Diary
          IconButton(
            tooltip: 'Photo Diary',
            icon: const Icon(Icons.photo_camera_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PhotoDiaryScreen(),
                ),
              );
            },
          ),
          // Лаб 10: Cloud Product Explorer
          IconButton(
            tooltip: 'Cloud Explorer',
            icon: const Icon(Icons.cloud_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProductListScreen(),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Избранное',
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesPage(),
                ),
              );
            },
          ),
          // Живой бейдж корзины (Provider)
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return IconButton(
                tooltip: 'Корзина',
                icon: Badge(
                  isLabelVisible: cart.count > 0,
                  label: Text('${cart.count}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CartPage(),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      // Нижняя панель: переключение между List и Grid
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab,
        onDestinationSelected: (index) {
          setState(() {
            currentTab = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.view_list_outlined),
            selectedIcon: Icon(Icons.view_list),
            label: 'Список',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Сетка',
          ),
          NavigationDestination(
            icon: Icon(Icons.sticky_note_2_outlined),
            selectedIcon: Icon(Icons.sticky_note_2),
            label: 'Заметки',
          ),
        ],
      ),
      body: isNotesTab
          ? const NotesView()
          : Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      search = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Поиск рецептов...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _buildContent(filteredRecipes),
              ),
            ],
          ),
    );
  }
}
